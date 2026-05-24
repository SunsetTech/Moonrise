local OOP = require"Moonrise.OOP"

local Routine = OOP.Declarator.Shortcuts"Threading.Routine"

---@vararg any
function Routine:InitializeThread(...)
end

function Routine:Step()
	error"not implemented"
end

function Routine:Loop()
	while true do 
		self:Step()
	end
end

---@vararg any
function Routine:Start(...)
	self:InitializeThread(...)
	self:Loop()
end

return Routine
