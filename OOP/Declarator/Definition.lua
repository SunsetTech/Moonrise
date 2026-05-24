---@diagnostic disable:trailing-space
local Tools = {
	Error = require"Moonrise.Tools.Error"
}

local Create = require"Moonrise.OOP.Create"
local Derive = require"Moonrise.OOP.Derive"
local Root = require"Moonrise.OOP.Class.Root"
local Linker = require"Moonrise.OOP.Class.Linker"
local Factory = require"Moonrise.OOP.Class.Factory"
local Constructor = require"Moonrise.OOP.Class.Constructor"

---@class OOP.Declarator.Definition
---@overload fun(Name: string, Inherits: table?, Static: table?, Dynamic: table?, Link: unknown?): OOP.Declarator.Definition
local Definition = Factory(
	Derive(
		"OOP.Declarator.Definition", {Factory, Constructor},
		{
			__instantiate = function(self, Name, Inherits, Static, Dynamic, Link)
				Inherits = Inherits or {Root}
				local Class = Create(
					self,
					Derive(
						Name, Inherits,
						Static, Dynamic, Link or Linker
					)
				)
				return Class
			end;
			
			__index = function(self, Key)
				print(("Definition member '%s' not found"):format(Key))
			end;
			
			__newindex = function(self, Key, Value)
				Tools.Error.CallerAssert(type(Key) == "string" and Key:sub(1,2) == "__", "Definition member must start with __")
				rawset(self, Key, Value)
			end;
		}
	)
)

return Definition
