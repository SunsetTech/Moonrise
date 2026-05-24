local Compatibility = require"Moonrise.Compatibility"
if Compatibility.Version.LuaJIT.Is() then
	require"table.new"
end

local Table = require"Moonrise.Tools.Table"
local Array = require"Moonrise.Tools.Array"
local Optimizable = require"Moonrise.Classes.Optimizable"
local Cleanable = require"Moonrise.Classes.Cleanable"

local OOP = require"Moonrise.OOP"

---@class Moonrise.Structure.OrderedMap: Moonrise.Classes.Optimizable, Moonrise.Classes.Cleanable
---@operator call:Moonrise.Structure.OrderedMap
---@field Pairs table<any, any>
---@field Keys any[]
---@field Present table<any, boolean>
local OrderedMap = OOP.Declarator.Shortcuts(
	"Moonrise.Structure.OrderedMap", {
		Optimizable, Cleanable
	}
)

---@param Key any
---@param Value any
function Add(self, Key, Value)
	if self.Present[Key] then
		self:Set(Key, Value)
	else
		self.Pairs[Key] = Value
		table.insert(self.Keys, Key)
		self.Present[Key] = true
	end
end OrderedMap.Add = Add

---@param self Moonrise.Structure.OrderedMap
---@param N integer
---@return any
---@return any
function GetPair(self,N)
	local Key = self.Keys[N]
	local Value = self.Pairs[Key]
	return Key, Value
end OrderedMap.GetPair = GetPair

---@param Key any
---@param Value any
local function Set(self, Key, Value)
	assert(self.Present[Key])
	self.Pairs[Key] = Value
end OrderedMap.Set = Set

---@param Key any
---@return any
local function Get(self, Key)
	return self.Pairs[Key]
end OrderedMap.Get = Get

---@return integer
local function NumKeys(self)
	return #self.Keys
end OrderedMap.NumKeys = NumKeys

---@diagnostic disable-next-line
local function Remove(self, Key)
	error"NYI"
end

---@param Instance Moonrise.Structure.OrderedMap
---@param Pairs table<string, any>
function OrderedMap:Initialize(Instance, Pairs, SizeHint)
	if SizeHint == nil then
		SizeHint = 0
	end
	if Compatibility.Version.LuaJIT.Is() then
		Instance.Pairs = Pairs or table.new(0,SizeHint)
		Instance.Keys = table.new(SizeHint, 0)
		Instance.Present = table.new(0, SizeHint)
	else
		Instance.Pairs = Pairs or {}
		Instance.Keys = {}
		Instance.Present = {}
	end
	if Pairs then
		for Key in pairs(Pairs) do
			table.insert(Instance.Keys, Key)
			Instance.Present[Key] = true
		end
	end
end

---@param Into Moonrise.Structure.OrderedMap
function OrderedMap:ShallowCopy(Into)
	Into = Into or OrderedMap(nil, #self.Keys)
	for Index, Key in ipairs(self.Keys) do
		Into.Keys[Index] = Key
		Into.Pairs[Key] = self.Pairs[Key]
		Into.Present[Key] = true
	end
end

function OrderedMap:Clean()
	Array.Clean(self.Keys)
	Table.Clean(self.Pairs)
	Table.Clean(self.Present)
end

return OrderedMap
