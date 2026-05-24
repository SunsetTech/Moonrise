local luv = require"luv"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")

local Functor = require"Moonrise.Structure.Functor"
local Pool = require"Moonrise.Heartstrings.Pool"
local Queue = require"Moonrise.Heartstrings.Queue"
local Handle = require"Moonrise.Heartstrings.Handle"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Timer: Heartstrings.Handle
---@field luvHandle uv.uv_timer_t
local Timer = OOP.Declarator.Shortcuts(
	"Heartstrings.Timer", {
		Handle
	}
)

function Timer:Initialize(Instance)
	Instance.luvHandle = luv.new_timer()
end

---@param Data {Object: Heartstrings.Timer, OnWake: function}
function SleepCallback(Data)
	Data.Object.luvHandle:stop()
	Data.OnWake()
end

function Timer:CallbackSleep(Duration, OnWake)
	self.luvHandle:start(
		Duration, 0,
		Functor(
			{
				Object = self;
				OnWake = OnWake;
			}, SleepCallback
		)
	)
end

function Timer:PoolSleep(Duration)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	self:CallbackSleep(Duration, Wake)
	Controller:Yield()
end

function Timer:QueueSleep(Duration)
	assert(cqueues.running(), "Must be executed inside a cqueue")
	local Promise, Wake = Queue.GeneratePromise()
	self:CallbackSleep(Duration, Wake)
	Promise()
end

local SleepRoutine = coroutine.create(
	---@param Request {Finished: boolean, Object: Heartstrings.Timer, Duration: number}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			Request.Object:Sleep(Request.Duration)
			Request.Finished = true
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Timer:BlockingSleep(Duration)
	local Controller = Pool()
	Controller:Wrap(
		SleepRoutine, {
			Finished = false;
			Object = self;
			Duration = Duration;
		}
	)
	Controller:Loop()
end

function Timer:Sleep(Duration, OnWake)
	if OnWake then
		self:CallbackSleep(Duration, OnWake)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		if Controller == nil then
			if Pool.Current() then
				self:PoolSleep(Duration)
			else
				self:BlockingSleep(Duration)
			end
		else
			self:QueueSleep(Duration)
		end
	end
end

return Timer
