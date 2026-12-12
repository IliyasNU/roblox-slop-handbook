--!strict
--[[
	CurrencyLedger: the single server-side writer of player balances.

	PURPOSE    All currency changes go through one validated path with a reason. Multi-currency costs
	           are atomic, and replayed transactions (receipts, trade ids, request nonces) apply once.
	API
		CurrencyLedger.new(config: Config): CurrencyLedger
		ledger:Attach(key: any, wallet: Wallet)            -- wallet lives in the player's save data
		ledger:Detach(key: any)
		ledger:Balance(key: any, currency: string): number
		ledger:CanAfford(key: any, costs: { [string]: number }): boolean
		ledger:Credit(key: any, currency: string, amount: number, reason: string): (boolean, string?)
		ledger:Debit(key: any, currency: string, amount: number, reason: string): (boolean, string?)
		ledger:Spend(key: any, costs: { [string]: number }, reason: string): (boolean, string?)
		ledger:ApplyOnce(key: any, transactionId: string, apply: () -> (boolean, string?)): (boolean, string?)
	TYPES
		Wallet = { balances: { [string]: number }, transactions: { string }? }
		Config = {
			currencies: { string },
			integerOnly: boolean?,        -- default true; set false for idle games with fractional income
			maxBalance: number?,          -- credits clamp here (default 1e15, below 2^53)
			maxTransactionIds: number?,   -- remembered ids per wallet (default 100)
			onChanged: ((key: any, currency: string, balance: number, delta: number, reason: string) -> ())?,
		}
	USAGE (server)
		local ledger = CurrencyLedger.new({ currencies = { "Coins", "Gems" }, onChanged = updateAttributes })
		ledger:Attach(player.UserId, profile.Data.wallet)
		local ok, err = ledger:Spend(player.UserId, { Coins = price }, "upgrade:net_strength")
	BEHAVIOR   Fails closed: unknown currency, unattached key, a non-finite amount, NaN, a non-positive
	           amount or (with integerOnly) a fractional amount return false with a reason and change nothing.
	           Spend checks every currency before changing any. ApplyOnce returns true with "duplicate"
	           if the id was applied before, without calling `apply` again.
	ERRORS     Invalid config raises at construction. Runtime problems return (false, reason).
	LIMITS     Callbacks passed to ApplyOnce must not yield, or atomicity is lost. Persistence is
	           the save system's job (ProfileStore). The ledger mutates the attached wallet table.
	GENRES     every game with currency
	VERIFIED   EXPERIMENTAL: static review only; tests/CurrencyLedger.spec.luau written, not yet executed.
]]

local CurrencyLedger = {}
CurrencyLedger.__index = CurrencyLedger

export type Wallet = { balances: { [string]: number }, transactions: { string }? }
export type Config = {
	currencies: { string },
	integerOnly: boolean?,
	maxBalance: number?,
	maxTransactionIds: number?,
	onChanged: ((key: any, currency: string, balance: number, delta: number, reason: string) -> ())?,
}

type Fields = {
	_currencies: { [string]: boolean },
	_integerOnly: boolean,
	_maxBalance: number,
	_maxIds: number,
	_onChanged: ((key: any, currency: string, balance: number, delta: number, reason: string) -> ())?,
	_wallets: { [any]: Wallet },
}
export type CurrencyLedger = typeof(setmetatable({} :: Fields, CurrencyLedger))

function CurrencyLedger.new(config: Config): CurrencyLedger
	assert(type(config.currencies) == "table" and #config.currencies > 0, "config.currencies must list currencies")
	local set: { [string]: boolean } = {}
	for _, name in config.currencies do
		set[name] = true
	end
	local maxBalance = config.maxBalance or 1e15
	assert(maxBalance > 0 and maxBalance ~= math.huge, "maxBalance must be finite and > 0")
	local fields: Fields = {
		_currencies = set,
		_integerOnly = if config.integerOnly == nil then true else config.integerOnly,
		_maxBalance = maxBalance,
		_maxIds = config.maxTransactionIds or 100,
		_onChanged = config.onChanged,
		_wallets = {},
	}
	return setmetatable(fields, CurrencyLedger)
end

function CurrencyLedger.Attach(self: CurrencyLedger, key: any, wallet: Wallet)
	assert(type(wallet) == "table" and type(wallet.balances) == "table", "wallet needs a balances table")
	for currency in self._currencies do
		if type(wallet.balances[currency]) ~= "number" or wallet.balances[currency] ~= wallet.balances[currency] then
			wallet.balances[currency] = 0 -- repair missing or NaN balances on attach
		end
	end
	if wallet.transactions == nil then
		wallet.transactions = {}
	end
	self._wallets[key] = wallet
end

function CurrencyLedger.Detach(self: CurrencyLedger, key: any)
	self._wallets[key] = nil
end

local function validAmount(self: CurrencyLedger, amount: any): (boolean, string?)
	if type(amount) ~= "number" or amount ~= amount or amount == math.huge or amount == -math.huge then
		return false, "amount must be a finite number"
	end
	if amount <= 0 then
		return false, "amount must be positive"
	end
	if self._integerOnly and amount ~= math.floor(amount) then
		return false, "amount must be an integer"
	end
	return true, nil
end

local function wallet(self: CurrencyLedger, key: any, currency: string): (Wallet?, string?)
	if not self._currencies[currency] then
		return nil, "unknown currency " .. tostring(currency)
	end
	local found = self._wallets[key]
	if found == nil then
		return nil, "no wallet attached for this key"
	end
	return found, nil
end

local function notify(self: CurrencyLedger, key: any, currency: string, balance: number, delta: number, reason: string)
	if self._onChanged then
		self._onChanged(key, currency, balance, delta, reason)
	end
end

function CurrencyLedger.Balance(self: CurrencyLedger, key: any, currency: string): number
	local found = wallet(self, key, currency)
	if found == nil then
		return 0
	end
	return found.balances[currency] or 0
end

function CurrencyLedger.CanAfford(self: CurrencyLedger, key: any, costs: { [string]: number }): boolean
	for currency, amount in costs do
		local found = wallet(self, key, currency)
		if found == nil or not validAmount(self, amount) or (found.balances[currency] or 0) < amount then
			return false
		end
	end
	return true
end

function CurrencyLedger.Credit(self: CurrencyLedger, key: any, currency: string, amount: number, reason: string): (boolean, string?)
	local found, err = wallet(self, key, currency)
	if found == nil then
		return false, err
	end
	local ok, amountErr = validAmount(self, amount)
	if not ok then
		return false, amountErr
	end
	local before = found.balances[currency] or 0
	local after = math.min(before + amount, self._maxBalance)
	found.balances[currency] = after
	notify(self, key, currency, after, after - before, reason)
	return true, nil
end

function CurrencyLedger.Debit(self: CurrencyLedger, key: any, currency: string, amount: number, reason: string): (boolean, string?)
	return self:Spend(key, { [currency] = amount }, reason)
end

function CurrencyLedger.Spend(self: CurrencyLedger, key: any, costs: { [string]: number }, reason: string): (boolean, string?)
	-- Validate everything first; change nothing unless every currency is affordable.
	local hasCost = false
	for currency, amount in costs do
		hasCost = true
		local found, err = wallet(self, key, currency)
		if found == nil then
			return false, err
		end
		local ok, amountErr = validAmount(self, amount)
		if not ok then
			return false, amountErr
		end
		if (found.balances[currency] or 0) < amount then
			return false, "insufficient " .. currency
		end
	end
	if not hasCost then
		return false, "no costs given"
	end
	local target = self._wallets[key] :: Wallet
	for currency, amount in costs do
		local after = target.balances[currency] - amount
		target.balances[currency] = after
		notify(self, key, currency, after, -amount, reason)
	end
	return true, nil
end

function CurrencyLedger.ApplyOnce(self: CurrencyLedger, key: any, transactionId: string, apply: () -> (boolean, string?)): (boolean, string?)
	assert(type(transactionId) == "string" and #transactionId > 0, "transactionId must be a non-empty string")
	local found = self._wallets[key]
	if found == nil then
		return false, "no wallet attached for this key"
	end
	local ids = found.transactions :: { string }
	if table.find(ids, transactionId) then
		return true, "duplicate"
	end
	local ok, err = apply()
	if not ok then
		return false, err
	end
	table.insert(ids, transactionId)
	while #ids > self._maxIds do
		table.remove(ids, 1)
	end
	return true, nil
end

return CurrencyLedger
