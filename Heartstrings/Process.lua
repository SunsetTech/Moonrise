local luv = require"luv"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local Queue = require"Moonrise.Heartstrings.Queue"

local Pool = require"Moonrise.Heartstrings.Pool"
local Handle = require"Moonrise.Heartstrings.Handle"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Process: Heartstrings.Handle
---@field luvHandle uv.uv_process_t
---@field PID integer
---@field Code integer
---@field Signal integer
---@overload fun(Path: string, Options: Heartstrings.Process.Options?, OnExit: fun(ExitCode: integer, Signal: integer)?): Heartstrings.Process
local Process = OOP.Declarator.Shortcuts(
	"Heartstrings.Process", {
		Handle
	}
)

---@class Heartstrings.Process.Options
---@field Arguments string[]?
---@field IO {In: Heartstrings.Stream?, Out: Heartstrings.Stream?, Error: Heartstrings.Stream?, Extra: Heartstrings.Stream[]?}?
---@field Environment string[]?
---@field CWD string?
---@field UID string?
---@field GID string?
---@field Verbatim boolean?
---@field Detached boolean?
---@field Hide boolean?

---@param Instance Heartstrings.Process
---@param Path string
---@param Options Heartstrings.Process.Options?
---@param OnExit fun(ExitCode: integer, Signal: integer)?
function Process:CallbackInitialize(Instance, Path, Options, OnExit)
	Options = Options or {}
	local InheritedIO
	if Options.IO then
		InheritedIO = {}
		if Options.IO.In then
			InheritedIO[1] = Options.IO.In.luvHandle;
		end
		if Options.IO.Out then
			InheritedIO[2] = Options.IO.Out.luvHandle;
		end
		if Options.IO.Error then
		InheritedIO[3] = Options.IO.Error.luvHandle;
		end
		if Options.IO.Extra then
			for Index, Object in pairs(Options.IO.Extra) do
				InheritedIO[3+Index] = Object.luvHandle
			end
		end
	end
	Instance.luvHandle, Instance.PID = luv.spawn(
		Path, {
			args = Options.Arguments;
			stdio = InheritedIO;
			env = Options.Environment;
			cwd = Options.CWD;
			uid = Options.UID;
			gid = Options.GID;
			detached = Options.Detached;
			hide = Options.Hide;
			verbatim = Options.Verbatim;
		}, 
		---@diagnostic disable-next-line:param-type-mismatch
		OnExit -- TODO: block if executed outside a controller and no callback passed, asyncify if executed inside a controller and no callback passed
	)
end

function Process:PoolInitialize(Instance, Path, Options)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	Process:CallbackInitialize(Instance, Path, Options, Wake)
	self.Code, self.Signal = Controller:Yield()
end

function Process:QueueInitialize(Instance, Path, Options)
	local Controller = cqueues.running()
	assert(Controller, "Must be executed inside a cqueue")
	local Promise, Callback = Queue.GeneratePromise()
	self:CallbackInitialize(Instance, Path, Options, Callback)
	self.Code, self.Signal = Promise()
end

local InitializeRoutine = coroutine.create(
	---@param Request {Finished: boolean, Code: integer, Signal:integer, Object: Heartstrings.Process, Path: string, Options: Heartstrings.Process.Options?}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			Process:Initialize(Request.Object, Request.Path, Request.Options)
			Request.Finished = true
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Process:BlockingInitialize(Instance, Path, Options)
	local Controller = Pool()
	local CoroutineData = {
		Finished = false;
		Object = Instance;
		Path = Path;
		Options = Options;
	}
	Controller:Wrap(InitializeRoutine, CoroutineData)
	Controller:Loop()
end

---@param Instance Heartstrings.Process
---@param Path string
---@param Options Heartstrings.Process.Options?
---@param OnExit fun(ExitCode: integer, Signal: integer)?
function Process:Initialize(Instance, Path, Options, OnExit)
	if OnExit then
		Process:CallbackInitialize(Instance, Path, Options, OnExit)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		if Controller == nil then
			if Pool.Current() then
				Process:PoolInitialize(Instance, Path, Options)
			else
				Process:BlockingInitialize(Instance, Path, Options)
			end
		else
			Process:QueueInitialize(Instance, Path, Options)
		end
	end
end

---@param Signal (string | integer)?
function Process:Kill(Signal)
	---@diagnostic disable-next-line:param-type-mismatch
	self.luvHandle:kill(Signal)
end

return Process
