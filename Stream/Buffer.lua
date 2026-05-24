local MutableBuffer = require"MutableBuffer"

local OOP = require"Moonrise.OOP"

---@class Moonrise.Stream.Buffer : Moonrise.Stream.Base
---@field private Position integer
---@field private Handle MutableBuffer
---@overload fun(Content: string?, InitialCapacity: integer?): Moonrise.Stream.Buffer
local Buffer = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.Buffer", {
		require"Moonrise.Stream.Base"
	}
)

---@param Instance Moonrise.Stream.Buffer
---@param Content string?
---@param InitialCapacity integer?
function Buffer:Initialize(Instance, Content, InitialCapacity)
	Instance.Handle = MutableBuffer.New(InitialCapacity)
	Instance.Position = 1
	Instance:Write(Content or "")
	Instance.Position = 1
end

---@return integer
function Buffer:Capacity()
	return self.Handle:Capacity()
end

---@return integer
function Buffer:At()
	return self.Position
end

function Buffer:Seek(Offset)
	self.Position = self.Position + Offset
end

function Buffer:Goto(Position)
	self.Position = Position
end

---@return integer
function Buffer:Size()
	return self.Handle:Size()
end

function Buffer:Read(Bytes)
	local Content = self:HelpRead(Bytes)
	return Content
end

---@param Bytes integer
---@return string | boolean
function Buffer:HelpRead(Bytes)
	local Content = self.Handle:Read(self.Position, Bytes)
	self.Position = self.Position + #Content
	return Content
end

---@param To integer
function Buffer:Trim(To)
	self.Handle:Trim(To)
end

---@param Count integer
---@param From integer
---@param To integer
function Buffer:Move(Count, From, To)
	self.Handle:Move(Count, From, To)
end

---@param Contents string
function Buffer:Write(Contents)
	self.Handle:Write(Contents, self.Position)
	self.Position = self.Position + #Contents
end

return Buffer

