local Derive = require"Moonrise.OOP.Derive"

--Defines a metatable that links calls to __new
return Derive(
	"OOP.Class.Instancer", {
		require"Moonrise.OOP.Class.RTTI"
	},
	{
		__call = function(self, ...)
			--[[local Instance = self:__new(...)
			return Instance]]
			local Instance = self:__instantiate(...)
			return Instance
		end;
	}
)
