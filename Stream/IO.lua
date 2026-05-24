
local OOP = require"Moonrise.OOP"

---@class Moonrise.Stream.IO : Moonrise.Stream.Base
---@field Handle file*
---@overload fun(Which: "in" | "out" | "err"): Moonrise.Stream.IO
local IO = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.IO", {
		require"Moonrise.Stream.Base"
	}
)

---@param Which "in" | "out" | "err"
function IO:Initialize(Instance, Which)
	local Handle
	if Which == "in" then
		Handle = io.stdin
	elseif Which == "out" then
		Handle = io.stdout
	elseif Which == "err" then
		Handle = io.stderr
	else
		error"Which must be one of in, out, or err"
	end
	Instance.Handle = Handle
end

---@param Bytes integer
---@return string
function IO:Read(Bytes)
	return self.Handle:read(Bytes) or ""
end

---@param Contents string
function IO:Write(Contents)
	self.Handle:write(Contents)
end

return IO
