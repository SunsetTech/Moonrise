---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Stream.Base"

---@alias Moonrise.Stream.Formatter.Indented.Color {[1]: integer, [2]: integer, [3]: integer}

---@class Moonrise.Stream.Formatter.Indented: Moonrise.Stream.Base
---@field Sink Moonrise.Stream.Base
---@field IndentLevel integer
---@field IndentString string
---@field ColorStack Moonrise.Stream.Formatter.Indented.Color[]
---@field StartOfLine boolean
---@overload fun(Sink: Moonrise.Stream.Base, IndentString: string?): Moonrise.Stream.Formatter.Indented
local Indented = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.Formatter.Indented", {
		Base
	}
)

---@param Instance Moonrise.Stream.Formatter.Indented
---@param Sink Moonrise.Stream.Base
---@param IndentString string?
function Indented:Initialize(Instance, Sink, IndentString)
	Instance.Sink = Sink
	Instance.IndentLevel = 0
	Instance.IndentString = IndentString or " "
	Instance.ColorStack = {}
	Instance.StartOfLine = true
end

function Indented:SetColor(Color)
	self:Write(("\27[38;2;%d;%d;%dm"):format(Color[1], Color[2], Color[3]))
end

function Indented:SetNormal()
	self:Write"\27[0m"
end

function Indented:PushColor(Color)
	table.insert(self.ColorStack, Color)
	self:SetColor(Color)
end

function Indented:PopColor()
	table.remove(self.ColorStack, #self.ColorStack)
	local Color = self.ColorStack[#self.ColorStack]
	if Color then
		self:SetColor(Color)
	else
		self:SetNormal()
	end
end

---@param Amount integer
function Indented:AdjustIndentation(Amount)
	self.IndentLevel = self.IndentLevel + Amount
end

---@return integer
function Indented:At()
	return self.Sink:At()
end

---@param Offset integer
function Indented:Seek(Offset)
	self.Sink:Seek(Offset)
end

---@param Position integer
function Indented:Goto(Position)
	self.Sink:Goto(Position)
end

---@return integer
function Indented:Size()
	return self.Sink:Size()
end

---@param String string
function Indented:Write(String)
	if self.StartOfLine then
		String = string.rep(self.IndentString, self.IndentLevel) .. String
		self.StartOfLine = false
	end
	String = String:gsub("\n", "\n".. string.rep(self.IndentString, self.IndentLevel)):gsub("\t+$","")
	if String:sub(#String, #String) == "\n" then
		self.StartOfLine = true
	end
	self.Sink:Write(String)
end

function Indented:AddLine(String)
	--error"Don't use me"
	--[[String = string.rep(self.IndentString, self.IndentLevel) .. String .."\n"
	self.Sink:Write(String)]]
end

function Indented:NewLine()
	self.Sink:Write"\n"
	self.StartOfLine = true
end

return Indented
