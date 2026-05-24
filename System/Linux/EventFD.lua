local ffiAvailable, ffi = pcall(require,"ffi")
if not ffiAvailable then return false end
require"JiFFI"

ffi.cdef[[
typedef uint64_t eventfd_t;
int eventfd(unsigned int initval, int flags);
int eventfd_read(int fd, eventfd_t *value);
int eventfd_write(int fd, eventfd_t value);
]]

local OOP = require"Moonrise.OOP"

---@class System.Linux.EventFD
---@field Descriptor integer
local EventFD = OOP.Declarator.Shortcuts"System.Linux.EventFD"

---@param Instance System.Linux.EventFD
---@param Value integer
---@param Flags integer
function EventFD:Initialize(Instance, Value, Flags)
	print(Instance, Value, Flags)
	Instance.Descriptor = ffi.C.eventfd(Value, Flags)
	if Instance.Descriptor == -1 then
		error("eventfd() error: ".. tostring(ffi.errno()))
	end
end

---@return integer
---@return userdata
function EventFD:Read()
	local Out = ffi.new"eventfd_t[1]"
	local Status = ffi.C.eventfd_read(self.Descriptor, Out)
	return Status, Out[1]
end

---@param Value userdata
---@return integer
function EventFD:Write(Value)
	return ffi.C.eventfd_write(self.Descriptor, Value)
end

---@return integer
function EventFD:Close()
	return ffi.C.close(self.Descriptor)
end

return EventFD
