local ffi = require"ffi"
local bit = require"bit"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local Linux = require"Moonrise.System.Linux"
local Posix = require"Moonrise.System.Posix"

local OOP = require"Moonrise.OOP"

---@alias Heartstrings.Event.Mode "Standard" | "Semaphore"

---@class Heartstrings.Event
---@field Handle System.Linux.EventFD
---@overload fun(Mode: Heartstrings.Event.Mode?): Heartstrings.Event
local Event = OOP.Declarator.Shortcuts"Heartstrings.Event"

---@param Instance Heartstrings.Event
---@param Mode Heartstrings.Event.Mode
function Event:Initialize(Instance, Mode)
	if Mode == "Semaphore" then
		Instance.Handle = Linux.EventFD(0, bit.bor(0x1, 0x80000, 0x800))
	else
		Instance.Handle = Linux.EventFD(0, bit.bor(0x80000, 0x800))
	end
	print("Created EventFD", Instance.Handle.Descriptor)
end

function Event:QueueSignal(Timeout)
	local Object = { -- TODO: we could cache this in the constructor
		events = "w";
		pollfd = self.Handle.Descriptor;
	}
	print("Polling", Object, Timeout)
	local Polled = cqueues.poll(Object, Timeout)
	print("Polled", Polled)
	if Polled == Object then
		local Status = self.Handle:Write(1)
		return Status == 0
	end
	return false
end

function Event:Signal(Timeout)
	local Controller
	if cqueuesAvailable then
		Controller = cqueues.running()
	end
	if Controller then
		return self:QueueSignal(Timeout)
	else
		error"NYI"
	end
end

function Event:QueueWait(Timeout)
	local Object = { -- TODO: same as above
		events = "r";
		pollfd = self.Handle.Descriptor;
	}
	local End, Remaining
	if Timeout ~= nil then
		End = Posix.Time.MilliToSeconds(Posix.Time.Wall()) + Timeout
		Remaining = Timeout
	end
	repeat
		local Polled = cqueues.poll(Object, Remaining)
		if Polled == Object then
			local Status, Value = self.Handle:Read()
			if Status == 0 then
				return true, Value
			end
		end
		if Remaining ~= nil then
			Remaining = End - Posix.Time.MilliToSeconds(Posix.Time.Wall())
		end
	until (Remaining ~= nil) and (Remaining <= 0)
	return false
end

function Event:Wait(Timeout)
	local Controller
	if cqueuesAvailable then
		Controller = cqueues.running()
	end
	if Controller == nil then
		error"NYI"
	else
		return self:QueueWait(Timeout)
	end
end

return Event
