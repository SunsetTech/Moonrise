---@diagnostic disable:trailing-space
local cqueuesAvailable, cqueues = pcall(require, "cqueues")
if not cqueuesAvailable then return false end

local Functional = require"Moonrise.Functional"

---@alias Heartstrings.Chamber.Specification {Body: function, Arguments: any[]?}

---@param Routines Heartstrings.Chamber.Specification[]
---@return function
---@return cqueues.class
local function Chamber(Routines)
	local Controller = cqueues.new()
	for _, Routine in ipairs(Routines) do
		Controller:wrap(
			Functional.Function.Bind(
				Routine.Body,
				table.unpack(Routine.Arguments or {})
			)
		)
	end
	
	local function Step(Timeout)
		local Success, Error, _, Thread = Controller:step(Timeout)
		if not Success then
			print("Error in ".. tostring(Thread) ..":")
			print(debug.traceback(Thread))
			error(Error)
		end
	end
	
	return Step, Controller
end; return Chamber
