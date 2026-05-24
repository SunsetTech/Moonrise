local Buffer = require"Moonrise.Stream.Buffer"
local Base = require"Moonrise.Stream.Base"
local OOP = require"Moonrise.OOP"

---@class Moonrise.Stream.Buffered: Moonrise.Stream.Base
---@field Target Moonrise.Stream.Base
---@field ReadBuffer Moonrise.Stream.Buffer
---@field ReadSize integer
local Buffered = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.Buffered", {
		Base
	}
)

---@param Instance Moonrise.Stream.Buffered
---@param Target Moonrise.Stream.Base
---@param ReadSize integer
function Buffered:Initialize(Instance, Target, ReadSize)
	if ReadSize == nil then
		ReadSize = 1024*4
	end
	Instance.Target = Target
	Instance.ReadBuffer = Buffer("", ReadSize)
	Instance.ReadSize = ReadSize
end

function Buffered:ReadBufferAvailable() --how much is available for reading
	return self.ReadBuffer:Size() - self.ReadBuffer:At() + 1
end

function Buffered:ReadBufferAvailableCapacity() --how much left until .ReadBuffer.Size
	return self.ReadBuffer.Size - self.ReadBuffer:Size()
end

function Buffered:Read(Count)
	if Count > self:ReadBufferAvailable() then
		local Over = Count - self:ReadBufferAvailable()
		local Contents = self.ReadBuffer:Read(self:ReadBufferAvailable())
		local Output, Error, Events = self.Target:Read(self.ReadSize)
		Contents = Contents .. (Output or ""):sub(1, Over)
		if Error or (Events and Events:find"d") then
			return Contents, Error, Events
		end
		---@cast Output string
		local Remaining = Output:sub(Over+1, #Output)
		self.ReadBuffer:Goto(1)
		self.ReadBuffer:Trim(1)
		self.ReadBuffer:Write(Remaining)
		self.ReadBuffer:Goto(1)
		return Contents
	else
		--[[if self:ReadBufferAvailable() == 0 then
			local Output = self.Target:Read(self.ReadBuffer:Capacity())
			self.ReadBuffer:Goto(1)
			self.ReadBuffer:Trim(1)
			self.ReadBuffer:Write(Output)
			self.ReadBuffer:Goto(1)
		end]]
		local Contents = self.ReadBuffer:Read(Count)
		return Contents
	end
end

function Buffered:Write(Contents)
	self.Target:Write(Contents)
end

return Buffered

