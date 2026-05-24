local luv = require"luv"

local Pool = require"Moonrise.Heartstrings.Pool"
local Queue = require"Moonrise.Heartstrings.Queue"
local Stream = require"Moonrise.Heartstrings.Stream"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Pipe: Heartstrings.Stream
---@field luvHandle uv.uv_pipe_t?
---@overload fun(): Heartstrings.Pipe
local Pipe = OOP.Declarator.Shortcuts(
	"Heartstrings.Pipe", {
		Stream
	}
)

---@param Instance Heartstrings.Pipe
function Pipe:Initialize(Instance)
	local luvHandle = luv.new_pipe()
	assert(luvHandle, "Couldn't create pipe")
		Stream:Initialize(Instance, luvHandle)
end

function Pipe:Open(FD)
	self.luvHandle:open(FD)
end

function Pipe:CallbackConnect(Path, OnConnect)
	return self.luvHandle:connect(
		Path,
		OnConnect
	)
end

function Pipe:PoolConnect(Path)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	self:CallbackConnect(Path, Wake)
	local Error = Controller:Yield()
	return Error
end

function Pipe:QueueConnect(Path)
	assert(coroutine.running(), "Must be executed inside a cqueue")
	local Promise, Wake = Queue.GeneratePromise()
	self:CallbackConnect(Path, Wake)
	local Error = Promise()
	return Error
end

local ConnectRoutine = coroutine.create(
	---@param Request {Error: string?, Object: Heartstrings.Pipe, Path: string}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			local Error = Request.Object:PoolConnect(Request.Path)
			Request.Error = Error
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Pipe:BlockingConnect(Path)
	local Controller = Pool()
	local Request = {
		Error = nil;
		Object = self;
		Path = Path;
	}
	Controller:Wrap(ConnectRoutine, Request)
	Controller:Loop()
	return Request.Error
end

function Pipe:Connect(Path, OnConnect)
	if OnConnect then
		self:CallbackConnect(Path, OnConnect)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		local Error
		if Controller == nil then
			if Pool.Current() then
				Error = self:PoolConnect(Path)
			else
				Error = self:BlockingConnect(Path)
			end
		else
			Error = self:QueueConnect(Path)
		end
		return Error
	end
end
return Pipe
