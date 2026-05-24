local luv = require"luv"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local Queue = require"Moonrise.Heartstrings.Queue"

local Pump = require"Moonrise.Heartstrings.Pump"
local Pool = require"Moonrise.Heartstrings.Pool"
local Functor = require"Moonrise.Structure.Functor"
local Handle = require"Moonrise.Heartstrings.Handle"
local Base = require"Moonrise.Stream.Base"
local OOP = require"Moonrise.OOP"

---@class Heartstrings.Stream: Heartstrings.Handle, Moonrise.Stream.Base
---@field luvHandle uv.uv_stream_t
---@overload fun(luvHandle: uv.uv_stream_t): Heartstrings.Stream
local Stream = OOP.Declarator.Shortcuts(
	"Heartstrings.Stream", {
		Handle, Base
	}
)

---@param Instance Heartstrings.Stream
---@param luvHandle uv.uv_stream_t
function Stream:Initialize(Instance, luvHandle)
		Handle:Initialize(Instance, luvHandle)
end

function Stream:CallbackShutdown(OnShutdown)
	self.luvHandle:shutdown(OnShutdown)
end

function Stream:PoolShutdown()
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local Wake = Controller:GenerateSignal()
	self:CallbackShutdown(Wake)
	local Error = Controller:Yield()
	return Error
end

function Stream:QueueShutdown()
	assert(cqueues.running(), "Must be executed inside a cqueue")
	local Promise, Callback = Queue.GeneratePromise()
	self:CallbackShutdown(Callback)
	local Error = Promise()
	return Error
end

local ShutdownRoutine = coroutine.create(
	---@param Request {Finished: boolean, Object: Heartstrings.Stream, Error: string?}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			Request.Error = Request.Object:Shutdown()
			Request.Finished = true
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Stream:BlockingShutdown()
	local Controller = Pool()
	local CoroutineData = {
		Finished = false;
		Error = nil;
		Object = self;
	}
	Controller:Wrap(ShutdownRoutine, CoroutineData)
	Controller:Loop()
	return CoroutineData.Error
end

function Stream:Shutdown(OnShutdown)
	if OnShutdown then
		self:CallbackShutdown(OnShutdown)
	else
		local Controller
		if cqueuesAvailable then
			Controller = cqueues.running()
		end
		if Controller == nil then
			if Pool.Current() then
				local Error = self:PoolShutdown()
				return Error
			else
				local Error = self:BlockingShutdown()
				return Error
			end
		else
			local Error = self:QueueShutdown()
			return Error
		end
	end
end

---@param Data {FD: integer, Count: integer, Wake: function, Poller: uv.uv_poll_t}
local function PollReadAtmostTrampoline(Data, Error, Events)
	Data.Poller:stop()
	if Error then
		Data.Wake(nil, Error, Events)
	else
		local Chunk = luv.fs_read(Data.FD, Data.Count)
		Data.Wake(Chunk, nil, Events)
	end
end

function Stream:PoolReadAtmost(Count)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local FD = self:Descriptor()
	assert(FD, "Couldn't get FD")
	local Poller = luv.new_poll(FD)
	assert(Poller, "Couldn't create Poller")
	Poller:start(
		---@diagnostic disable-next-line:param-type-mismatch
		"rd", Functor(
			{
				FD = FD;
				Count = Count;
				Wake = Controller:GenerateSignal();
				Poller = Poller;
			}, PollReadAtmostTrampoline
		)
	)
	local Chunk, Error, Events = Controller:Yield()
	return Chunk, Error, Events
end

function Stream:QueueReadAtmost(Count)
	assert(cqueues.running(), "Must be executed inside a cqueue")
	local FD = self:Descriptor()
	assert(FD, "Couldn't get FD")
	local Poller = luv.new_poll(FD)
	assert(Poller, "Couldn't create Poller")
	local Promise, Callback = Queue.GeneratePromise()
	Poller:start(
		"rd", Functor(
			{
				FD = FD;
				Count = Count;
				Wake = Callback;
				Poller = Poller;
			}, PollReadAtmostTrampoline
		)
	)
	local Chunk, Error, Events = Promise()
	return Chunk, Error, Events
end

local ReadAtmostRoutine = coroutine.create(
	---@param Request {Chunk: string, Error: string, Events: string, Object: Heartstrings.Stream, Count: integer}
	function (Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			Request.Chunk, Request.Error, Request.Events = Request.Object:PoolReadAtmost(Request.Count)
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Stream:BlockingReadAtmost(Count)
	local Controller = Pool()
	local CoroutineData = {
		Chunk = nil;
		Error = nil;
		Events = nil;
		Object = self;
		Count = Count;
	}
	Controller:Wrap(ReadAtmostRoutine, CoroutineData)
	Controller:Loop(Pump)
	return CoroutineData.Chunk, CoroutineData.Error, CoroutineData.Events
end

function Stream:ReadAtmost(Count)
	local Controller
	if cqueuesAvailable then
		Controller = cqueues.running()
	end
	if Controller == nil then
		if Pool.Current() then -- NOTE: cooperative with coroutine
			local Chunk, Error, Events = self:PoolReadAtmost(Count)
			return Chunk, Error, Events
		else -- NOTE: synchronous
			local Chunk, Error, Events = self:BlockingReadAtmost(Count)
			return Chunk, Error, Events
		end
	else
		local Chunk, Error, Events = self:QueueReadAtmost(Count)
		return Chunk, Error, Events
	end
end

function Stream:ReadExactly(Count)
	local Contents = ""
	local Error, Events
	repeat
		local Chunk
		Chunk, Error, Events = self:ReadAtmost(Count - #Contents)
		if Chunk then
			Contents = Contents .. Chunk
		end
	until (#Contents == Count) or Error or Events
	return Contents, Error, Events
end

function Stream:Read(Count, Mode)
	Mode = Mode or "Atmost"
	local Contents, Error, Events
	if Mode == "Exactly" then
		Contents, Error, Events = self:ReadExactly(Count)
	elseif Mode == "Atmost" then
		Contents, Error, Events = self:ReadAtmost(Count)
	elseif Mode == "Atleast" then
		error"NYI"
	end
	return Contents, Error, Events
end

---@param Data {FD: integer, Contents: string, Wake: function}
local function PollWriteSomeTrampoline(Data, Error, Events)
	if Error or Events:find"d" then
		Data.Wake(nil, Error, Events)
	else
		local Count = luv.fs_write(Data.FD, Data.Contents)
		Data.Wake(Count)
	end
end

function Stream:PoolWriteSome(Contents)
	local Controller = Pool.Current()
	assert(Controller, "Must be executed inside a Pool")
	local FD = self:Descriptor()
	assert(FD, "Couldn't get FD")
	local Poller = luv.new_poll(FD)
	assert(Poller, "Couldn't create Poller")
	local Wake = Controller:GenerateSignal()
	Poller:start(
		"wd", Functor(
			{
				FD = FD;
				Contents = Contents;
				Wake = Wake;
			}, PollWriteSomeTrampoline
		)
	)
	local Count, Error, Events = Controller:Yield()
	Poller:stop()
	return Count, Error, Events
end

function Stream:QueueWriteSome(Contents)
	assert(cqueues.running(), "Must be executed inside a cqueue")
	local FD = self:Descriptor()
	assert(FD, "Couldn't get Descriptor")
	local Poller = luv.new_poll(FD)
	assert(Poller, "Couldn't create Poller")
	local Promise, Wake = Queue.GeneratePromise()
	Poller:start(
		"wd", Functor(
			{
				FD = FD;
				Contents = Contents;
				Wake = Wake;
			}, PollWriteSomeTrampoline
		)
	)
	local Count, Error, Events = Promise()
	Poller:stop()
	return Count, Error, Events
end

local WriteSomeRoutine = coroutine.create(
	---@param Request {Finished: boolean, Count: integer?, Error: string?, Events: string?, Object: Heartstrings.Stream, Contents: string}
	function(Request)
		while true do
			local Controller = Pool.Current()
			assert(Controller, "Must be executed inside a Pool")
			Request.Count, Request.Error, Request.Events = Request.Object:PoolWriteSome(Request.Contents)
			Request.Finished = true
			Controller:Forget(coroutine.running())
			Request = coroutine.yield()
		end
	end
)

function Stream:BlockingWriteSome(Contents)
	local Controller = Pool()
	local CoroutineData = {
		Finished = false;
		Count = nil;
		Error = nil;
		Events = nil;
		Object = self;
		Contents = Contents;
	}
	Controller:Wrap(WriteSomeRoutine, CoroutineData)
	Controller:Loop()
	return CoroutineData.Count, CoroutineData.Error, CoroutineData.Events
end

function Stream:WriteSome(Contents)
	local Controller
	if cqueuesAvailable then
		Controller = cqueues.running()
	end
	if Controller == nil then
		if Pool.Current() then
			local Count, Error, Events = self:PoolWriteSome(Contents)
			return Count, Error, Events
		else
			local Count, Error, Events = self:BlockingWriteSome(Contents)
			return Count, Error, Events
		end
	else
		local Count, Error, Events = self:QueueWriteSome(Contents)
		return Count, Error, Events
	end
end

function Stream:WriteAll(Contents)
	local Count, Error, Events
	repeat
		Count, Error, Events = self:WriteSome(Contents)
		if Count ~= nil then
			Contents = Contents:sub(Count + 1)
		end
	until (Contents == "") or Error or Events
	return Count, Error, Events
end

function Stream:Write(Contents, Mode)
	Mode = Mode or "Exactly"
	local Count, Error, Events
	if Mode == "Exactly" then
		Count, Error, Events = self:WriteAll(Contents)
	elseif Mode == "Some" then
		Count, Error, Events = self:WriteSome(Contents)
	end
	return Count, Error, Events
end

---@param Backlog integer
---@param Callback fun(Error: string?)
---@return 0|nil
function Stream:Listen(Backlog, Callback)
	return self.luvHandle:listen(Backlog, Callback)
end

---@param Target Heartstrings.Stream
---@return 0|nil
function Stream:Accept(Target)
	return self.luvHandle:accept(Target.luvHandle)
end

return Stream
