local cqueuesAvailable, cqueues = pcall(require, "cqueues")
local function pack(...)
	return {...}
end
table.pack = table.pack or pack
if cqueuesAvailable then
	cqueues.promise = require"cqueues.promise"
end
local Functor = require"Moonrise.Structure.Functor"

local function PromiseSetTrampoline(Data, ...)
	Data.Promise:set(true, table.pack(...))
end

local function PromiseGetTrampoline(Data)
	local Results = Data.Promise:get()
	return (unpack or table.unpack)(Results, 1, Results.n)
end

if cqueuesAvailable then
	local Queue; Queue = {
		GeneratePromise = function()
			local Promise = cqueues.promise.new()
			local Callback = Functor(
				{
					Promise = Promise;
				}, PromiseSetTrampoline
			)
			local Getter = Functor(
				{
					Promise = Promise;
				}, PromiseGetTrampoline
			)
			return Getter, Callback
		end
	}; return Queue;
end
