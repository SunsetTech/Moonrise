unpack = unpack or table.unpack
require"Moonrise.Import.Install".All()
local OOP = require"Moonrise.OOP"
local Create = require"Moonrise.OOP.Create"
local Base = OOP.Declarator.Shortcuts"Moonrise.OOP.Tests.Base"
local ffi = require"ffi"
ffi.cdef[[
typedef struct {
	int Value;
} BaseClass;
]]
function Base:__instantiate(...)
	--print(...)
	--local Instance, ID = Create(self)
	local Instance = self.__metatype()
	local ID = tostring(Instance)

	print("Base:__instantiate", self, ID)
	self:__register(Instance, ID)
	self:__initialize(Instance,...)	
	return Instance
end;
function Base:Initialize(Instance)
	Instance.Value = 6
end
Base.__metatype = ffi.metatype("BaseClass", Base)

InstanceBase = Base()

print(Base, InstanceBase, InstanceBase.Value)

local Derived = OOP.Declarator.Shortcuts(
	"Moonrise.OOP.Tests.Derived", {
		Base
	}
)

InstanceDerived = Derived()

print(Derived, InstanceDerived, InstanceDerived.Value)
