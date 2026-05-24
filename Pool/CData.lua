-- TODO: fix this
local ffi = require"ffi"
local OOP = require"Moonrise.OOP"

local CData = OOP.Declarator.Shortcuts"Moonrise.Pool.CData"

function CData:Initialize(Instance)
	Instance.Free = {}
	Instance.ReferenceCounts = setmetatable({},{__mode="k"})
	Instance.Finalizer = function(Object)
		Instance.ReferenceCounts[Object] = 1
		Instance:Release(Object)
	end
end

function CData:Create()
	error"Must be implemented"
end

function CData:Prepare(Object, ...)
	error"Must be implemented"
end

function CData:Release(Object)
	self.ReferenceCounts[Object] = self.ReferenceCounts[Object] - 1
	if self.ReferenceCounts[Object] == 0 then
		ffi.gc(Object, nil)
		self.ReferenceCounts[Object] = nil
		table.insert(self.Free, Object)
	end
end

function CData:Reference(Object)
	self.ReferenceCounts[Object] = self.ReferenceCounts[Object] + 1
end

function CData:Obtain(...)
	if #self.Free == 0 then
		Object = self:Create()
	else
		Object = table.remove(self.Free)
	end
	self.ReferenceCounts[Object] = 1
	self:Prepare(Object, ...)
	return ffi.gc(Object, self.Finalizer)
end

return CData
