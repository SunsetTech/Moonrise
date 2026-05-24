local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Stream.Base"

---@class Moonrise.Stream.Circular: Moonrise.Stream.Base
---@field Storage Moonrise.Stream.Base
---@field ReadPointer integer
---@field WritePointer integer
local Circular = OOP.Declarator.Shortcuts(
	"Moonrise.Stream.Circular", {
		Base
	}
)

---@param Instance Moonrise.Stream.Circular
---@param Storage Moonrise.Stream.Base
function Circular:Initialize(Instance, Storage)
	Instance.Storage = Storage
	Instance.ReadPointer = 1
	Instance.WritePointer = 1
end

function Circular:Capacity()
	return self.Storage:Size()
end

function Circular:Size()
	if self.ReadPointer > self.WritePointer then
		local DistanceToEnd = self:Capacity() - self.ReadPointer
		local DistanceFromStart = self.WritePointer
		return DistanceFromStart + DistanceToEnd
	else
		return self.WritePointer - self.ReadPointer
	end
end

function Circular:RemainingCapacity()
	if self.WritePointer > self.ReadPointer then
		local DistanceToEnd = self:Capacity() - self.WritePointer
		local DistanceFromStart = self.ReadPointer
		return DistanceFromStart + DistanceToEnd
	else
		return self.ReadPointer - self.WritePointer
	end
end

function Circular:Read(Count)
end

function Circular:Write(Contents)

end

return Circular
