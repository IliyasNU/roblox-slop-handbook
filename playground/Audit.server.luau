-- Local, transient QA fixture. Do not include this script in a production project.
assert(
	game.PlaceId == 0 and game:GetService("RunService"):IsStudio() and workspace:FindFirstChild("HandbookAuditOnly"),
	"Lab only"
)
local Players = game:GetService("Players")
Players.CharacterAutoLoads = false
local storage = game:GetService("ReplicatedStorage")
local modules = storage.Modules
local Guard = require(modules.RemoteGuard.RemoteGuard)
local Ledger = require(modules.CurrencyLedger.CurrencyLedger)
local Schema = require(modules.DataSchema.DataSchema)
local Curves = require(modules.ProgressionCurves.ProgressionCurves)
local schema = Schema.new({
	version = 2,
	defaults = { balances = { Stars = 0 } },
	migrations = {
		[2] = function(data)
			data.balances = { Stars = data.legacyStars }
			data.legacyStars = nil
			return data
		end,
	},
})
local ledger = Ledger.new({ currencies = { "Stars" } })
local ready = {}
local remote = Instance.new("RemoteEvent")
remote.Name = "Harvest"
local connection = Guard.connect(remote, {
	args = { Guard.t.enum({ "collect" }) },
	rate = { capacity = 3, refillPerSecond = 2 },
	onReject = function(player, why)
		player:SetAttribute("LabRejection", why)
	end,
}, function(player)
	if not ready[player] then
		local data = schema:Migrate({ legacyStars = 0 })
		ledger:Attach(player, data)
		ready[player] = true
	end
	local previous = ledger:Balance(player, "Stars")
	local amount = Curves.linear(25, 5, math.floor(previous / 100))
	assert(ledger:Credit(player, "Stars", amount, "lab"))
	remote:FireClient(player, ledger:Balance(player, "Stars"), amount)
end)
Players.PlayerRemoving:Connect(function(player)
	ledger:Detach(player)
	ready[player] = nil
end)
script.Destroying:Connect(function()
	connection:Disconnect()
end)
remote.Parent = storage
local vecCheck = Guard.t.vector3({ maxMagnitude = 100 })
assert((vecCheck(Vector3.new(3, 4, 0))), "valid vector rejected")
assert(not (vecCheck(Vector3.new(3e38, 3e38, 3e38))), "infinite magnitude vector accepted")
local ok, result = pcall(require, script.Parent.Specs.run)
workspace:SetAttribute("SpecsPassed", ok and result == true)
if not ok then
	error(result)
end
