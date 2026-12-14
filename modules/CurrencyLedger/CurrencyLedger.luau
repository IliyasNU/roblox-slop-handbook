--!strict
--[[
	CurrencyLedger: the single server-side writer of player balances.

	PURPOSE    All currency changes go through one validated path with a reason. Multi-currency costs
	           commit together. ApplyOnce remembers a bounded window of local request IDs.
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
	           if the id is still in the window, without calling `apply` again.
	ERRORS     Invalid config raises at construction. Malformed wallets raise on Attach. Transaction callback errors propagate.
	LIMITS     Callbacks must never yield. Validate before writing. No rollback or durable receipts. Persistence is
	           the save system's job (ProfileStore). The ledger mutates the attached wallet table.
	GENRES     every game with currency
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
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
	_pending: { [Wallet]: boolean },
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
	local window = config.maxTransactionIds or 100
	assert(window >= 1 and window < math.huge and window % 1 == 0, "invalid transaction window")
	assert(config.integerOnly == false or (maxBalance % 1 == 0 and maxBalance < 2 ^ 53), "invalid integer cap")
	local fields: Fields = {
		_currencies = set,
		_integerOnly = if config.integerOnly == nil then true else config.integerOnly,
		_maxBalance = maxBalance,
		_maxIds = config.maxTransactionIds or 100,
		_onChanged = config.onChanged,
		_wallets = {},
		_pending = {},
	}
	return setmetatable(fields, CurrencyLedger)
end

function CurrencyLedger.Attach(self: CurrencyLedger, key: any, wallet: Wallet)
	assert(type(wallet) == "table" and type(wallet.balances) == "table", "wallet needs a balances table")
	for currency in self._currencies do
		local v = wallet.balances[currency]
		assert(
			v == nil
				or (type(v) == "number" and v >= 0 and v <= self._maxBalance and (not self._integerOnly or v % 1 == 0)),
			"invalid balance for " .. currency
		)
	end
	local history = wallet.transactions
	if history ~= nil then
		assert(type(history) == "table", "invalid transaction list")
		local count = 0
		for i, id in history do
			count += 1
			assert(
				type(i) == "number" and i % 1 == 0 and i >= 1 and i <= #history and type(id) == "string" and #id > 0,
				"invalid transaction entry"
			)
		end
		assert(count == #history, "sparse transaction list")
	end
	for currency in self._currencies do
		if wallet.balances[currency] == nil then
			wallet.balances[currency] = 0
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
		local callback = self._onChanged
		local ok, err = pcall(function()
			callback(key, currency, balance, delta, reason)
			return true
		end)
		if not ok then
			local log: any = warn or print
			log("[CurrencyLedger] observer failed: " .. tostring(err))
		end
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
	if next(costs) == nil then
		return false
	end
	for currency, amount in costs do
		local found = wallet(self, key, currency)
		if found == nil or not validAmount(self, amount) or (found.balances[currency] or 0) < amount then
			return false
		end
	end
	return true
end

function CurrencyLedger.Credit(
	self: CurrencyLedger,
	key: any,
	currency: string,
	amount: number,
	reason: string
): (boolean, string?)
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

function CurrencyLedger.Debit(
	self: CurrencyLedger,
	key: any,
	currency: string,
	amount: number,
	reason: string
): (boolean, string?)
	return self:Spend(key, { [currency] = amount }, reason)
end

function CurrencyLedger.Spend(
	self: CurrencyLedger,
	key: any,
	costs: { [string]: number },
	reason: string
): (boolean, string?)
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
	end
	for currency, amount in costs do
		notify(self, key, currency, target.balances[currency], -amount, reason)
	end
	return true, nil
end

function CurrencyLedger.ApplyOnce(
	self: CurrencyLedger,
	key: any,
	transactionId: string,
	apply: () -> (boolean, string?)
): (boolean, string?)
	assert(type(transactionId) == "string" and #transactionId > 0, "transactionId must be a non-empty string")
	local found = self._wallets[key]
	if found == nil then
		return false, "no wallet attached for this key"
	end
	local ids = found.transactions :: { string }
	if table.find(ids, transactionId) then
		return true, "duplicate"
	end
	if self._pending[found] then
		return false, "transaction in progress"
	end
	self._pending[found] = true
	local ran, ok, err = pcall(apply)
	self._pending[found] = nil
	if not ran then
		error(ok, 0)
	end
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
