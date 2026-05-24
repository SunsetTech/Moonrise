local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local Queue = require"Moonrise.Heartstrings.Queue"
local Pool = require"Moonrise.Heartstrings.Pool"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Handle
---@field luvHandle uv.uv_handle_t
local Handle = OOP.Declarator.Shortcuts"Heartstrings.Handle"

function Handle:Initialize(Instance, luvHandle)
	Instance.luvHandle = luvHandle
end

function Handle:IsActive()
	return self.luvHandle:is_active()
end

function Handle:IsClosing()
	return self.luvHandle:is_closing()
end

function Handle:CallbackClose(OnClose)
	self.luvHandle:close(OnClose)
end

function Handle:PoolClose()
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	self:CallbackClose(Wake)
	Controller:Yield()
end

function Handle:QueueClose()
	local Controller = cqueues.running()
	assert(Controller, "Must be executed inside a cqueue")
	local Promise, Callback = Queue.GeneratePromise()
	self:CallbackClose(Callback)
	Promise()
end

local CloseRoutine = coroutine.create(
	---@param Request {Finished: boolean, Object: Heartstrings.Handle}
	function(Request)
		while true do
			Request.Object:Close()
			Request.Finished = true
			Pool.Current():Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Handle:BlockingClose()
	local Controller = Pool()
	Controller:Wrap(
		CloseRoutine, {
			Finished = false;
			Object = self;
		}
	)
	Controller:Loop()
end

function Handle:Close(OnClose)
	if OnClose then
		self:CallbackClose(OnClose)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		if Controller == nil then
			if Pool.Current() then
				self:PoolClose()
			else
				self:BlockingClose()
			end
		else
			self:QueueClose()
		end
	end
end

function Handle:Reference()
	self.luvHandle:ref()
end

function Handle:Unreference()
	self.luvHandle:unref()
end

function Handle:HasReference()
	return self.luvHandle:has_ref()
end

function Handle:SendBufferSize(Size)
	return self.luvHandle:send_buffer_size(Size)
end

function Handle:ReceiveBufferSize(Size)
	return self.luvHandle:recv_buffer_size(Size)
end

function Handle:Descriptor()
	return self.luvHandle:fileno()
end

function Handle:Type()
	return self.luvHandle:get_type()
end

return Handle
