local Package = {}

---@param Value number
---@param Low number
---@param High number
---@return number
function Package.Clamp(Value,Low,High)
	return math.max(Low,math.min(Value,High))
end

---@param Value number
---@param Low number
---@param High number
---@return boolean
function Package.InRange(Value,Low,High)
	return Low <= Value and Value <= High
end

---@param Low number
---@param High number
---@param Precision number
---@return number
function Package.RandomFloat(Low,High,Precision)
	return math.random(Low*(10^Precision),High*(10^Precision))/(10^Precision)
end

---@param Value number
---@return integer
function Package.Closest(Value)
	if (Value < math.floor(Value) + 0.5) then
		return math.floor(Value)
	else
		return math.ceil(Value)
	end
end

---@param Value number
---@param Min number
---@param Max number
---@return number
function Package.Wrap(Value,Min,Max)
	local Stride = Max - Min
	if (Stride > 0) then
		Stride = Stride + 1
	elseif (Stride < 0) then
		Stride = Stride - 1
	end
	return ((Value - Min) % (Stride)) + Min
end

return Package
