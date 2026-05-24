---@diagnostic disable:trailing-space
local Compatibility = require"Moonrise.Compatibility"
if Compatibility.Version.LuaJIT.Is() then
	require"table.new"
	require"table.clear"
end

local Array = {}

function Array.Clean(Target)
	if table.clear then
		table.clear(Target)
	else
		for Index = #Target, 1, -1 do
			table.remove(Target, Index)
		end
	end
end

---@generic Type
---@param In Type[]
function Array.Last(In)
	return In[#In]
end

---@generic Type
---@param ArrayA Type[]
---@param ArrayB Type[]
---@param StartA integer?
---@param StartB integer?
---@return Type[]
function Array.FindMatch(ArrayA,ArrayB,StartA,StartB)
	StartA = StartA or 1
	StartB = StartB or 1
	local Match = {}
	for AIndex = StartA,#ArrayA do
		local AItem = ArrayA[AIndex]
		local BItem = ArrayB[StartB+(AIndex-1)]
		if (AItem == BItem) then
			table.insert(Match,AItem)
		else
			break
		end
	end
	return Match
end

---@generic Type
---@param In Type[]
---@param What Type[]
---@return integer[]
function Array.FindSequence(In,What)
	local Indexes = {}
	local Stride = #What-1
	if (#In >= #What) then
		for Index = 1, #In-Stride do
			local SliceMatches = true
			for Offset = 1, Stride do
				if (In[Index+(Offset-1)] ~= What[Offset]) then
					SliceMatches = false
					break
				end
			end
			if (SliceMatches) then
				table.insert(Indexes,Index)
			end
		end
	end
	return Indexes
end

---@generic Type
---@param Source Type[]
---@return Type[]
function Array.Reverse(Source)
	local Result = {}
	
	for _,Value in pairs(Source) do
		table.insert(Result,1,Value)
	end
	
	return Result
end

---@generic Type
---@param Source Type[]
---@param From integer?
---@param To integer?
---@param Into Type[]?
---@return Type[]
function Array.Slice(Source, From, To, Into, At)
	if At == nil then At = 1 end
	if From == nil then From = 1 end
	if To == nil then To = #Source end
	if Into == nil then
		if table.new then
			Into = table.new(To - From + 1, 0) 
		else
			Into = {}
		end
	end
	
	for Index = From, To do
		--table.insert(Into, At + Index, Source[Index])
		Into[At+Index-From] = Source[Index]
	end
	
	return Into
end

function Array.ShallowCopy(Source, Into)
	local At
	if Into then
		At = #Into + 1
	else
		At = 1
	end
	Into = Array.Slice(Source, 1, #Source, Into, At)
	return Into
end

---@generic Type 
---@param Sources Type[][]
---@return Type[]
function Array.Concat(Sources)
	local Merged = {}
	for _,Source in pairs(Sources) do
		Array.ShallowCopy(Source, Merged)
	end
	return Merged
end

return Array
