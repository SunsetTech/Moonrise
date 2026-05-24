local OOP = require"Moonrise.OOP"

local Condition = require"Moonrise.Heartstrings.Condition"

---@class Heartstrings.Mailbox: Heartstrings.Condition
---@field Messages any[]
local Mailbox = OOP.Declarator.Shortcuts(
	"Heartstrings.Mailbox", {
		Condition
	}
)

---@param Instance Heartstrings.Mailbox
function Mailbox:Initialize(Instance)
		Condition:Initialize(Instance)
	Instance.Messages = {}
end

function Mailbox:Wait()
	Condition.Wait(self)
	local Messages = self.Messages
	self.Messages = {}
	return Messages
end

function Mailbox:Finished()
	return #self.Messages == 0
end

function Mailbox:Send(Message)
	table.insert(self.Messages, Message)
	self:Wake()
end

return Mailbox
