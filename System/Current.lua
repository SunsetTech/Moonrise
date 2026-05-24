-- TODO: the owl
local Detect = require"Moonrise.System.Detect"

if Detect.Platform.Linux() then
	return require"Moonrise.System.Linux"
end
