--!strict
--[[
	NumberFormat: player-facing number formatting (1.23M, 4,567, 1h 02m).

	PURPOSE    Simulator and incremental numbers must stay readable at every size, and the formatting
	           must be correct at the boundaries (999.99K becomes 1M, not 1000K).
	API
		NumberFormat.abbreviate(value: number, decimals: number?, trimZeros: boolean?): string
		        -- 950 -> "950", 1234 -> "1.23K", 1e6 -> "1M", 1.5e15 -> "1.5Qa"; decimals default 2
		NumberFormat.commas(value: number): string            -- 1234567 -> "1,234,567" (integer part)
		NumberFormat.duration(seconds: number): string        -- 45 -> "45s", 75 -> "1m 15s", 3720 -> "1h 02m"
		NumberFormat.SUFFIXES: { string }
	BEHAVIOR   Rounds half away from zero at the chosen decimals, then re-checks the tier so rounding up
	           to 1000 moves to the next suffix. Beyond the last suffix (1e63) it uses scientific notation
	           ("1.23e66"). Negative values keep their sign. NaN -> "NaN", infinity -> "inf" or "-inf".
	ERRORS     none; non-number input raises (programmer error)
	LIMITS     Short-scale English suffixes. Localize the suffix table if needed.
	GENRES     simulators, tycoons, incremental, RPG damage numbers
	VERIFIED   EXPERIMENTAL. See research/audits/2026-12-13-independent-audit.md for per-environment evidence and limitations.
]]

local NumberFormat = {}

NumberFormat.SUFFIXES = {
	"",
	"K",
	"M",
	"B",
	"T",
	"Qa",
	"Qi",
	"Sx",
	"Sp",
	"Oc",
	"No",
	"De",
	"UDe",
	"DDe",
	"TDe",
	"QaDe",
	"QiDe",
	"SxDe",
	"SpDe",
	"OcDe",
	"NoDe",
	"Vg",
}

local function roundTo(value: number, decimals: number): number
	local factor = 10 ^ decimals
	if value >= 0 then
		return math.floor(value * factor + 0.5) / factor
	end
	return -math.floor(-value * factor + 0.5) / factor
end

local function fixed(value: number, decimals: number, trimZeros: boolean): string
	local text = string.format("%." .. decimals .. "f", value)
	if trimZeros and decimals > 0 then
		text = string.gsub(text, "0+$", "")
		text = string.gsub(text, "%.$", "")
	end
	return text
end

function NumberFormat.abbreviate(value: number, decimals: number?, trimZeros: boolean?): string
	assert(type(value) == "number", "abbreviate expects a number")
	if value ~= value then
		return "NaN"
	elseif value == math.huge then
		return "inf"
	elseif value == -math.huge then
		return "-inf"
	end
	local places = if decimals == nil then 2 else decimals
	assert(
		type(places) == "number" and places == places and places >= 0 and places <= 10 and places % 1 == 0,
		"decimals must be an integer in [0, 10]"
	)
	local trim = if trimZeros == nil then true else trimZeros
	local sign = if value < 0 then "-" else ""
	local magnitude = math.abs(value)

	if magnitude < 1000 then
		local rounded = roundTo(magnitude, places)
		if rounded == 0 then
			return fixed(0, places, trim)
		end
		if rounded < 1000 then
			return sign .. fixed(rounded, places, trim)
		end
		magnitude = rounded -- rounding reached 1000: fall through to the K tier
	end

	local tier = math.floor(math.log10(magnitude) / 3) -- 1 = K, 2 = M ...
	local mantissa = roundTo(magnitude / 10 ^ (tier * 3), places)
	if mantissa >= 1000 then
		tier += 1
		mantissa = roundTo(mantissa / 1000, places)
	end
	local suffix = NumberFormat.SUFFIXES[tier + 1]
	if suffix == nil then
		local exponent = math.floor(math.log10(magnitude))
		local coefficient = roundTo(magnitude / 10 ^ exponent, places)
		if coefficient >= 10 then
			exponent += 1
			coefficient = roundTo(coefficient / 10, places)
		end
		return sign .. fixed(coefficient, places, trim) .. "e" .. exponent
	end
	return sign .. fixed(mantissa, places, trim) .. suffix
end

function NumberFormat.commas(value: number): string
	assert(type(value) == "number", "commas expects a number")
	if value ~= value or value == math.huge or value == -math.huge then
		return tostring(value)
	end
	local truncated = math.floor(math.abs(value))
	if truncated == 0 then
		return "0"
	end
	local sign = if value < 0 then "-" else ""
	local digits = string.format("%.0f", truncated)
	local groups = {}
	local first = #digits % 3
	if first > 0 then
		table.insert(groups, string.sub(digits, 1, first))
	end
	for index = first + 1, #digits, 3 do
		table.insert(groups, string.sub(digits, index, index + 2))
	end
	return sign .. table.concat(groups, ",")
end

function NumberFormat.duration(seconds: number): string
	assert(type(seconds) == "number", "duration expects a number")
	if seconds ~= seconds then
		return "NaN"
	elseif seconds == math.huge then
		return "inf"
	elseif seconds <= 0 then
		return "0s"
	end
	local total = math.floor(seconds)
	local hours = total // 3600
	local minutes = (total % 3600) // 60
	local secs = total % 60
	if hours > 0 then
		return string.format("%dh %02dm", hours, minutes)
	elseif minutes > 0 then
		return string.format("%dm %02ds", minutes, secs)
	end
	return string.format("%ds", secs)
end

return NumberFormat
