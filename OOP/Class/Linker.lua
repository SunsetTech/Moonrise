local Create = require"Moonrise.OOP.Create"
local Derive = require"Moonrise.OOP.Derive"

return require"Moonrise.OOP.Class.Factory"(
	Derive(
		"OOP.Class.Linker", {
			require"Moonrise.OOP.Class.Constructor"
		},
		{
			__index = function(self, Name)
				return self.Generators[Name]
			end;
			
			__newindex = function(self, Name, Generator)
				self.Generators[Name] = Generator
			end;
			
			__call = function(self, Target, Destination)
				Destination = Destination or Target
				for Name, Generator in pairs(self.Generators) do
					Destination[Name] = Generator(self.Static, Target)
				end
				return Destination
			end;
			
			__instantiate = function(self, Static, Generators)
				return Create(
					self, {
						Static = Static;
						Generators = Generators or {};
					}
				)
			end;
		}
	)
)
