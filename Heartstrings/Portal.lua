---@diagnostic disable:trailing-space
local Event = require"Moonrise.Heartstrings.Event"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Portal
---@field Counter Heartstrings.Event
---@field Hub userdata
---@field Key string
---@overload fun(Hub: userdata): Heartstrings.Portal
local Portal = OOP.Declarator.Shortcuts"Heartstrings.Portal"

---@param Instance Heartstrings.Portal
---@param Hub userdata
function Portal:Initialize(Instance, Hub)
	Instance.Counter = Event("Semaphore")
	Instance.Hub = Hub
	Instance.Key = OOP.Reflection.ID.Of(self, false)
end

function Portal:Send(Value)
	print("Sending", self.Key, Value)
	self.Hub:send(self.Key, Value)
	if not self.Counter:Signal(0) then
		error"Counter is somehow full, this is likely a symptom of a bug"
	end
	print"Sent"
end

function Portal:Receive(Timeout)
	if self.Counter:Wait(Timeout) then
		return self.Hub:receive(self.Key)
	end
end

return Portal
