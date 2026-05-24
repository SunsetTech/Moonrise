---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Stream.Base"

---@alias Moonrise.Stream.Formatter.Fancy.Color {[1]: integer, [2]: integer, [3]: integer}

---@class Moonrise.Stream.Formatter.Fancy: Moonrise.Stream.Base
---@field Sink Moonrise.Stream.Base
---@field Level integer
---@field ColorStack Moonrise.Stream.Formatter.Fancy.Color[]
---@overload fun(Sink: Moonrise.Stream.Base, IndentString: string?): Moonrise.Stream.Formatter.Fancy
local Fancy = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.Formatter.Fancy", {
		Base
	}
)

---@param Instance Moonrise.Stream.Formatter.Fancy
---@param Sink Moonrise.Stream.Base
function Fancy:Initialize(Instance, Sink)
	Instance.Sink = Sink
	Instance.Level = 0
	Instance.ColorStack = {}
end

function Fancy:SetColor(Color)
	self:Write(("\27[38;2;%d;%d;%dm"):format(Color[1], Color[2], Color[3]))
end

function Fancy:SetNormal()
	self:Write"\27[0m"
end

function Fancy:PushColor(Color)
	table.insert(self.ColorStack, Color)
	self:SetColor(Color)
end

function Fancy:PopColor()
	table.remove(self.ColorStack, #self.ColorStack)
	local Color = self.ColorStack[#self.ColorStack]
	if Color then
		self:SetColor(Color)
	else
		self:SetNormal()
	end
end

---@return integer
function Fancy:At()
	return self.Sink:At()
end

---@param Offset integer
function Fancy:Seek(Offset)
	self.Sink:Seek(Offset)
end

---@param Position integer
function Fancy:Goto(Position)
	self.Sink:Goto(Position)
end

---@return integer
function Fancy:Size()
	return self.Sink:Size()
end

function Fancy:Open(With)
	local Content = string.rep("│ ", self.Level - 1)
	Content = Content .. (self.Level > 0 and "├─┓" or "╻")
	Content = Content .. With
	self.Sink:Write(Content .."\n")
	self.Level = self.Level + 1
end

function Fancy:Close(With)
	self.Level = self.Level - 1
	local Content = string.rep("│ ", self.Level)
	Content = Content .. "╹"
	Content = Content .. With
	self.Sink:Write(Content .."\n")
end

---@param String string
function Fancy:Write(String)
	String = String:gsub("\n", "\n".. string.rep("│ ", self.Level))
	self.Sink:Write(String)
end

function Fancy:AddLine(Content)
	if self.Level > 0 then
		Content = "│".. Content
	end
	self.Sink:Write(string.rep("│ ", self.Level-1) .. Content .."\n")
end

return Fancy
