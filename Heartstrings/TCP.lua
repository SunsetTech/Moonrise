local luv = require"luv"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")

local Pool = require"Moonrise.Heartstrings.Pool"
local Queue = require"Moonrise.Heartstrings.Queue"
local Stream = require"Moonrise.Heartstrings.Stream"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.TCP: Heartstrings.TCP.Class
---@overload fun()

---@class Heartstrings.TCP.Class: Heartstrings.Stream
---@field luvHandle uv.uv_tcp_t
---@overload fun(Flags: string?): Heartstrings.TCP
local TCP = OOP.Declarator.Shortcuts(
	"Heartstrings.TCP", {
		Stream
	}
)

---@param Instance Heartstrings.TCP
---@param Flags string?
function TCP:Initialize(Instance, Flags)
	local luvHandle = luv.new_tcp(Flags)
	assert(luvHandle, "Coudn't create TCP socket")
		Stream:Initialize(Instance, luvHandle)
end

function TCP:Open(Socket)
	return self.luvHandle:open(Socket)
end

function TCP:NoDelay(Enable)
	return self.luvHandle:nodelay(Enable)
end

function TCP:KeepAlive(Enable, Delay)
	return self.luvHandle:keepalive(Enable, Delay)
end

function TCP:SimultaneousAccepts(Enable)
	return self.luvHandle:simultaneous_accepts(Enable)
end

function TCP:Bind(Address, Port, Flags)
	return self.luvHandle:bind(Address, Port, Flags)
end

function TCP:GetPeerName()
	return self.luvHandle:getpeername()
end

function TCP:GetSockName()
	return self.luvHandle:getsockname()
end

function TCP:CallbackConnect(Host, Port, OnConnect)
	return self.luvHandle:connect(
		Host, Port,
		OnConnect
	)
end

function TCP:PoolConnect(Host, Port)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	self:CallbackConnect(Host, Port, Wake)
	local Error = Controller:Yield()
	return Error
end

function TCP:QueueConnect(Host, Port)
	assert(coroutine.running(), "Must be executed inside a cqueue")
	local Promise, Wake = Queue.GeneratePromise()
	self:CallbackConnect(Host, Port, Wake)
	local Error = Promise()
	return Error
end

local ConnectRoutine = coroutine.create(
	---@param Request {Error: string?, Object: Heartstrings.TCP, Host: string, Port: integer}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			local Error = Request.Object:PoolConnect(Request.Host, Request.Port)
			Request.Error = Error
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function TCP:BlockingConnect(Host, Port)
	local Controller = Pool()
	local Request = {
		Error = nil;
		Object = self;
		Host = Host;
		Port = Port;
	}
	Controller:Wrap(ConnectRoutine, Request)
	Controller:Loop()
	return Request.Error
end

function TCP:Connect(Host, Port, OnConnect)
	if OnConnect then
		self:CallbackConnect(Host, Port, OnConnect)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		local Error
		if Controller == nil then
			if Pool.Current() then
				Error = self:PoolConnect(Host, Port)
			else
				Error = self:BlockingConnect(Host, Port)
			end
		else
			Error = self:QueueConnect(Host, Port)
		end
		return Error
	end
end

return TCP
