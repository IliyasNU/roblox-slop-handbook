--!strict
local CurrencyLedger = require("../modules/CurrencyLedger/CurrencyLedger")

local function setup(options: any?)
	local changes = {}
	local config = options or {}
	config.currencies = config.currencies or { "Coins", "Gems" }
	config.onChanged = function(_, currency, balance, delta, reason)
		table.insert(changes, { currency, balance, delta, reason })
	end
	local ledger = CurrencyLedger.new(config)
	local wallet: CurrencyLedger.Wallet = { balances = { Coins = 100 } }
	ledger:Attach(1, wallet)
	return ledger, wallet, changes
end

return function(t: any)
	t.describe("CurrencyLedger", function()
		t.it("repairs missing balances on attach and credits with a reason", function()
			local ledger, wallet, changes = setup()
			t.expect(wallet.balances.Gems).toBe(0)
			t.expect((ledger:Credit(1, "Coins", 50, "quest"))).toBe(true)
			t.expect(ledger:Balance(1, "Coins")).toBe(150)
			local expectedChange: { any } = { "Coins", 150, 50, "quest" }
			t.expect(changes[1]).toEqual(expectedChange)
		end)
		t.it("refuses invalid amounts and unknown currencies without changing anything", function()
			local ledger = setup()
			for _, amount in { 0 / 0, math.huge, -5, 0, 1.5 } do
				t.expect((ledger:Credit(1, "Coins", amount, "bad"))).toBe(false)
			end
			t.expect((ledger:Credit(1, "Robux", 5, "bad"))).toBe(false)
			t.expect((ledger:Credit(2, "Coins", 5, "no wallet"))).toBe(false)
			t.expect(ledger:Balance(1, "Coins")).toBe(100)
		end)
		t.it("spends atomically across currencies", function()
			local ledger = setup()
			ledger:Credit(1, "Gems", 3, "gift")
			local ok, reason = ledger:Spend(1, { Coins = 50, Gems = 5 }, "bundle")
			t.expect(ok).toBe(false)
			t.expect(reason).toBe("insufficient Gems")
			t.expect(ledger:Balance(1, "Coins")).toBe(100)
			t.expect((ledger:Spend(1, { Coins = 50, Gems = 3 }, "bundle"))).toBe(true)
			t.expect(ledger:Balance(1, "Coins")).toBe(50)
			t.expect(ledger:Balance(1, "Gems")).toBe(0)
		end)
		t.it("clamps credits at maxBalance", function()
			local ledger = setup({ maxBalance = 120 })
			ledger:Credit(1, "Coins", 1000, "big")
			t.expect(ledger:Balance(1, "Coins")).toBe(120)
		end)
		t.it("applies a transaction id once and trims old ids", function()
			local ledger, wallet = setup({ maxTransactionIds = 2 })
			local applied = 0
			local function grant()
				applied += 1
				return ledger:Credit(1, "Gems", 10, "receipt")
			end
			t.expect((ledger:ApplyOnce(1, "purchase-1", grant))).toBe(true)
			local again, note = ledger:ApplyOnce(1, "purchase-1", grant)
			t.expect(again).toBe(true)
			t.expect(note).toBe("duplicate")
			t.expect(applied).toBe(1)
			ledger:ApplyOnce(1, "purchase-2", grant)
			ledger:ApplyOnce(1, "purchase-3", grant)
			t.expect(wallet.transactions).toEqual({ "purchase-2", "purchase-3" })
		end)
	end)
end
