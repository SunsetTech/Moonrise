-- TODO: make more JIT friendly and reduce allocation/GC pressure
local Stack = require"Moonrise.Tools.Stack"
local Functor = require"Moonrise.Structure.Functor"
local DefaultPump = require"Moonrise.Heartstrings.Pump"
local OOP = require"Moonrise.OOP"
local cqueuesAvailable, cqueues = pcall(require, "cqueues")
if cqueuesAvailable then
	cqueues.promise = require"cqueues.promise"
end

---@type Heartstrings.Pool[]
local Controllers = {}

---@class Heartstrings.Pool
---@field Waiting {[1]: thread, [2]: any[]?}[]
---@field Count integer
---@field Request boolean
---@overload fun(): Heartstrings.Pool
local Pool = OOP.Declarator.Shortcuts"Heartstrings.Pool"

---@return Heartstrings.Pool?
---@return thread?
function Pool.Current()
	local Controller = Stack.Peek(Controllers)
	local Coroutine = coroutine.running()
	return Controller, Coroutine
end

---@param Instance Heartstrings.Pool
function Pool:Initialize(Instance)
	Instance.Waiting = {} -- coroutines that have received an event
	Instance.Count = 0
	Instance.Request = false
end

function Pool:Enter()
	Stack.Push(Controllers, self)
end

function Pool:Exit()
	assert(Stack.Pop(Controllers) == self, "Enter/Exit mismatch")
end

function Pool:HandleError(Coroutine, Success, ErrorOrReturn, ...)
	self.Request = false
	if not Success then
		print(ErrorOrReturn)
		print(debug.traceback(Coroutine))
	else
		return ErrorOrReturn, ...
	end
end


function Pool:Yield(...)
	self.Request = true
	return coroutine.yield(...)
end

function Pool:Wake(Routine, ...)
	return self:HandleError(Routine, coroutine.resume(Routine, ...))
end

local function PackageResults(Success, First, ...)
	return Success, First, {...}
end

function Pool:Join(Routine, ...)
	local Waiting = {Routine, {...}}
	while true do
		self:Enter()
		local Success, FirstOrError, Rest = PackageResults(coroutine.resume(Waiting[1], (unpack or table.unpack)(Waiting[2])))
		self:Exit()
		assert(Success, FirstOrError)
		if self.Request then
			self.Request = false
			local Parent = Stack.Peek(Controllers)
			assert(Parent, "Must be executed inside a parent pool")
			Parent:Rest(coroutine.running())
			assert(#self.Waiting < 2, "huh")
			Waiting = self.Waiting[1]
			self.Waiting = {}
		else
			return FirstOrError, (unpack or table.unpack)(Rest)
		end
	end
end

---@param MethodOrRoutine function | thread
function Pool:Wrap(MethodOrRoutine, ...)
	local Coroutine = MethodOrRoutine
	if type(MethodOrRoutine) == "function" then
		Coroutine = coroutine.create(MethodOrRoutine)
	end
	self:Enter()
	self:Wake(Coroutine, ...)
	if coroutine.status(Coroutine) == "suspended" then
		self.Count = self.Count + 1
	end
	self:Exit()
end

---@param Routine thread
---@param Data any
function Pool:Ready(Routine, ...)
	Stack.Push(self.Waiting, {Routine, {...}})
end

---@param Routine thread
function Pool:Rest(Routine)
	self:Ready(Routine)
	coroutine.yield()
end

---@param Routine thread
function Pool:Forget(Routine)
	self.Count = self.Count - 1
end

function Pool:Step(Pump)
	if Pump then
		Pump()
	else
		local Parent = Stack.Peek(Controllers)
		if Parent then
			Parent:Rest(coroutine.running())
		else
			DefaultPump()
		end
	end
	self:Enter()
	local Managed = self.Waiting
	self.Waiting = {}
	for Index = 1, #Managed do
		local Waiting = Managed[Index]
		self:Wake(Waiting[1], (unpack or table.unpack)(Waiting[2]))
		if coroutine.status(Waiting[1]) == "dead" then
			self.Count = self.Count - 1
		end
	end
	self:Exit()
end

---@param Data {Object: Heartstrings.Pool, Coroutine: thread}
local function SignalTrampoline(Data, ...)
	Data.Object:Ready(Data.Coroutine, ...)
end

---@return function
function Pool:GenerateSignal()
	local Coroutine = coroutine.running()
	return Functor(
		{
			Object = self;
			Coroutine = Coroutine;
		}, SignalTrampoline
	)
end

function Pool:Loop(Pump)
	repeat
		self:Step(Pump)
	until self.Count == 0
end

return Pool
