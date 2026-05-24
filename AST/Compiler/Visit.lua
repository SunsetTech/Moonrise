---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Stream = require"Moonrise.Stream"
local Out = Stream.Formatter.Fancy(Stream.IO"out")

---@param Router fun(Node: Adapt.Transform.Base, Maps: Adapt.Execution.State.Map, ...: any): any
---@param Node Adapt.Transform.Base
---@param Maps Adapt.Execution.State.Map
---@return any
local function Visit(Router, Node, Maps, ...)
	Out:Open(tostring(Router) .."(".. (Maps.Name[Node] or "???") ..")(".. (OOP.Reflection.Type.Name(Node) or "???") ..")")
	local Result = Router(Node, Maps, ...)
	Out:Close(tostring(Result))
	return Result
end

return Visit
