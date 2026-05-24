local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local condition
if cqueuesAvailable then
	condition = require"cqueues.condition"
end
local luvAvailable, luv = pcall(require, "luv")

local Functor = require"Moonrise.Structure.Functor"
local Pool = require"Moonrise.Heartstrings.Pool"

local OOP = require"Moonrise.OOP"

---@param Data {Pointer: {Handle: uv.uv_async_t}, Wake: function}
local function AsyncTrampoline(Data)
	Data.Pointer.Handle:close(Data.Wake)
end

---@alias Heartstrings.Condition.State "Sleeping" | "Awake"
---@alias Heartstrings.Condition.Sleeper function | cqueues.condition.class | uv.uv_async_t

---@class Heartstrings.Condition
---@field State Heartstrings.Condition.State
---@field Waiters Heartstrings.Condition.Sleeper[]
---@overload fun(): Heartstrings.Condition
local Condition = OOP.Declarator.Shortcuts"Heartstrings.Condition"

---@param Instance Heartstrings.Condition
function Condition:Initialize(Instance)
	Instance.State = "Awake"
	Instance.Waiters = {}
end

function Condition:Finished()
	return true
end

function Condition:Wait()
	if self.State == "Awake" and self:Finished() then
		self.State = "Sleeping"
	end
	if self.State == "Sleeping" then
		if cqueuesAvailable and cqueues.running() then -- cqueues version
			local Handle = condition.new()
			table.insert(self.Waiters, Handle)
			Handle:wait()
		elseif Pool.Current() then -- Heartstrings version
			local Wake = Pool.Current():GenerateSignal()
			if luvAvailable and luv.loop_mode() then
				local Pointer = {}
				local Handle = luv.new_async(
					Functor(
						{
							Pointer = Pointer;
							Wake = Wake;
						}, AsyncTrampoline
					)
				)
				Pointer.Handle = Handle
				table.insert(self.Waiters, Handle)
				Pool.Current():Yield()
			else
				table.insert(self.Waiters, Wake)
				Pool.Current():Yield()
			end
		end
	end
end

function Condition:Wake()
	if self.State == "Sleeping" then
		local Waiters = self.Waiters
		self.Waiters = {}
		for _, Waiter in ipairs(Waiters) do
			if cqueuesAvailable and condition.type(Waiter) then
				---@cast Waiter cqueues.condition.class
				Waiter:signal()
			elseif type(Waiter) == "function" then
				Waiter()
			elseif luvAvailable and (luv.handle_get_type(Waiter) == "async") then
				---@cast Waiter uv.uv_async_t
				Waiter:send()
			end
		end
	end
	self.State = "Awake"
end

return Condition
