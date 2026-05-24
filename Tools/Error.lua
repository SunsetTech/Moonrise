---@diagnostic disable:trailing-space
local Error; Error = {
	DisableWrapping = true;
	---comment
	---@param At integer?
	---@param Offset integer?
	---@return integer
	Location = function(At, Offset)
		return (At or 1) + (Offset or 0)
	end;
	
	Here = {
		---comment
		---@param At integer?
		---@return integer
		Location = function(At)
			return Error.Location(At, 1)
		end;
		
		---comment
		---@param Message string
		---@param At integer
		Throw = function(Message, At)
			error(
				Message, 
				Error.Here.Location(At)
			)
		end;
		
		---comment
		---@param Passed boolean
		---@param Message string
		---@param At integer
		Assert = function(Passed, Message, At)
			if not Passed then
				Error.Here.Throw(
					Message, 
					Error.Here.Location(At)
				)
			end
		end;
		
		---comment
		---@param At integer
		---@param Succeeded boolean
		---@param ... any
		---@return ...
		Test = function(At, Succeeded, ...)
			if Succeeded then
				return ...
			else
				local Message = ...
				Error.Here.Throw(
					Message,
					Error.Here.Location(At)
				)
			end
		end;
	};
	
	Caller = {
		---comment
		---@param At integer?
		---@return integer
		Location = function(At)
			return Error.Location(At, 2)
		end;
		
		---comment
		---@param Message string
		---@param At integer?
		Throw = function(Message, At)
			Error.Here.Throw(
				Message, 
				Error.Caller.Location(At)
			)
		end;
		
		---comment
		---@param Function function
		---@param At integer?
		---@return fun(...):unknown
		Wrap = function(Function, At)
			if Error.DisableWrapping then
				return Function
			else
				return function(...)
					return Error.Here.Test(
						Error.Here.Location(At),
						pcall(Function, ...)
					)
				end
			end
		end;
		
		---comment
		---@param Passed boolean
		---@param Message string
		---@param At integer?
		Assert = function(Passed, Message, At)
			Error.Here.Assert(
				Passed, Message, 
				Error.Caller.Location(At)
			)
		end;
		
		---comment
		Unimplemented = function()
			Error.Caller.Throw"Function not implemented"
		end;
	};
}

Error.Assert = Error.Here.Assert
Error.CallerError = Error.Caller.Throw
Error.CallerAssert = Error.Caller.Assert
Error.NotImplemented = Error.Caller.Unimplemented
Error.Rethrow = Error.Caller.Rethrow

function Error.NotMine(Function, ...)
	return Error.Caller.Wrap(Function)(...)
end

return Error
