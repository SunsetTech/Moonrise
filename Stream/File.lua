local OOP = require"Moonrise.OOP"

---@class Moonrise.Stream.File : Moonrise.Stream.Base
---@operator call:Moonrise.Stream.File
---@field Handle file*
local File = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.File", {
		require"Moonrise.Stream.Base"
	}
)

---@param Path string
---@param Mode string #TODO better type for this
function File:Initialize(Instance, Path, Mode)
	local Handle = io.open(Path, Mode)
	assert(Handle)
	Instance.Handle = Handle
	Instance.At = File.At
	Instance.Seek = File.Seek
	Instance.Goto = File.Goto
	Instance.Size = File.Size
	Instance.Read = File.Read
	Instance.Write = File.Write
	Instance.Position = 0
end

---@return integer
function File:At()
	--local Position = self.Handle:seek"cur"
	return self.Position
end

function File:Seek(Offset)
	self.Handle:seek("cur", Offset)
	self.Position = self.Position + Offset
end

function File:Goto(Position)
	self.Handle:seek("set", Position)
	self.Position = Position
end

---@return integer
function File:Size()
	local Current = self:At()
	local Size = self.Handle:seek"end"
	
	self.Handle:seek("set", Current)
	
	return Size
end

---@param Bytes integer
---@return string
function File:Read(Bytes)
	local Read = self.Handle:read(Bytes) or ""
	self.Position = self.Position + #Read
	return Read
end

---@param Contents string
function File:Write(Contents)
	self.Handle:write(Contents)
	self.Position = self.Position + #Contents
end

return File
