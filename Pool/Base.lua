local OOP = require"Moonrise.OOP"

local Optimizable = require"Moonrise.Classes.Optimizable"

---@alias Moonrise.Pool.Base.Object userdata | table

---@class Moonrise.Pool.Base: Moonrise.Classes.Optimizable
---@field Free Moonrise.Pool.Base.Object[]
---@field ReferenceCounts table<Moonrise.Pool.Base.Object, integer>
---@overload fun(): Moonrise.Pool.Base
local Base = OOP.Declarator.Shortcuts(
	"Moonrise.Pool.Base", {
		Optimizable
	}
)

---@param Instance Moonrise.Pool.Base
function Base:Initialize(Instance)
	Instance.Free = {}
	Instance.ReferenceCounts = setmetatable({},{__mode="k"})
end

---@param ... any
---@return Moonrise.Pool.Base.Object
---@diagnostic disable-next-line:unused-local
function Base:Create(...)
	error"Must be implemented"
end

---@param Object Moonrise.Pool.Base.Object
---@param ... any
---@diagnostic disable-next-line:unused-local
function Base:Prepare(Object, ...)
	error"Must be implemented"
end

---@protected
---@param Object Moonrise.Pool.Base.Object
function Base:Return(Object)
	table.insert(self.Free, Object)
end

---@param ... any
---@return Moonrise.Pool.Base.Object
function Base:Retrieve(...)
	local Object = table.remove(self.Free)
	self:Prepare(Object, ...)
	return Object
end

---@param ... any
---@return Moonrise.Pool.Base.Object
function Base:Obtain(...)
	local Object
	if #self.Free == 0 then
		Object = self:Create(...)
	else
		Object = self:Retrieve(...)
	end
	self.ReferenceCounts[Object] = 1
	return Object
end

---@param Object Moonrise.Pool.Base.Object
function Base:Release(Object)
	self.ReferenceCounts[Object] = self.ReferenceCounts[Object] - 1
	if self.ReferenceCounts[Object] == 0 then
		self.ReferenceCounts[Object] = nil
		self:Return(Object)
	end
end

---@param Object Moonrise.Pool.Base.Object
function Base:Reference(Object)
	self.ReferenceCounts[Object] = self.ReferenceCounts[Object] + 1
end

return Base
