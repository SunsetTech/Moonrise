local Create = require"Moonrise.OOP.Create"
local Derive = require"Moonrise.OOP.Derive"
local Instancer = require"Moonrise.OOP.Class.Instancer";

return Create(
	Instancer,
	Derive(
		"OOP.Class.Factory", {
			require"Moonrise.OOP.Class.Constructor";
			Instancer;
		},
		{
			__instantiate = function(self, Definition)
				local Instance, ID = Create(self, Definition)
				return Instance, ID
			end;
		}
	)
)
