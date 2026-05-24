---@diagnostic disable:trailing-space
local Error = require"Moonrise.Tools.Error"
local Derive = require"Moonrise.OOP.Derive"
local Factory = require"Moonrise.OOP.Class.Factory"
local Definition = require"Moonrise.OOP.Declarator.Definition"

local Shortcuts = Factory(
	Derive(
		"OOP.Declarator.Shortcuts", {Definition},
		{
			__newindex = function(Type, Key, Value)
				if Key == "Initialize" then
					Type.__initialize = Value
				elseif Key == "Parents" then
					Error.Caller.Throw"Can't override Parents field"
				elseif Key:sub(1,2) == "__" then
					rawset(Type, Key, Value)
				else
					Type.__members[Key] = Value
				end
			end;
			
			__index = function(Type, Key)
				if Key == "Initialize" then
					return Type.__initialize
				elseif Key == "Parents" then
					return Type.__parents
				elseif Key:sub(1,2) == "__" then
					print(("Definition member '%s' not found"):format(Key))
				else
					return Type.__members[Key]
				end
			end;
		}
	)
)

return Shortcuts
