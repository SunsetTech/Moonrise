---@diagnostic disable:trailing-space
math.randomseed(os.time()) --TODO remove me

local String = require"Moonrise.Tools.String"
local Array = require"Moonrise.Tools.Array"

local Create = require"Moonrise.OOP.Create"
local Derive = require"Moonrise.OOP.Derive"

local function colorize_string(Color, input)
    --[[-- Generate a random 24-bit color
    local r = Color[1]
    local g = Color[2]
    local b = Color[3]

    -- Create an ANSI escape code to set the terminal foreground color
    local ansi_code = string.format("\27[38;2;%d;%d;%dm", r, g, b)

    -- Wrap the input string with the generated color and reset code
    local colorized = ansi_code .. input .. "\27[0m"
	]]
    return input
end

local function GenerateColor()
	return {math.random(0,255), math.random(0,255), math.random(0,255)}
end

return Derive(
	"OOP.Class.Root", {
		require"Moonrise.OOP.Class.Constructor"
	},
	{
		__instantiate = function(self, ...)
			local Instance, ID = Create(self)
			self:__register(Instance, ID)
			self:__initialize(Instance, ...)
			return Instance
		end;
		
		__register = function(self, Instance, ID)
			--[[ID = ID:gsub("table: ", "")
			self.__instancecolor[Instance] = GenerateColor()
			self.__colorizedinstanceid[Instance] = colorize_string(self.__instancecolor[Instance], ID)
			self.__instanceid[Instance] = ID]] -- TODO: can we make this less expensive?
			self.__instanceid[Instance] = "ID Disabled"
		end;
		
		__index = function()
		end;
	},
	{
		__index = function(_, Derived)
			return function(LHS, Key)
				local Value = Derived.__members[Key]
				
				local Inherits = Derived.__inherits
				local Index, Length = 1, #Inherits
				
				while 
						 (Value == nil)
					and Index <= Length 
				do
					if (Inherits[Index].__index) then
						Value = Inherits[Index].__index(LHS, Key)
					end
					Index = Index + 1
				end
				return Value
			end
		end;
		
		--[[__copy = function(_, Derived) --- TODO: rethink or delete this
			return function(RHS)
				local LHS = Derived:__instantiate()
					Derived:__mirror(LHS, RHS)
				return LHS
			end
		end;]]
		
		__parents = function(_, Derived)
			local Parents = {}
			
			for Index = 1, #Derived.__inherits do
				local Inherit = Derived.__inherits[Index]
				local Name = Array.Last(String.Explode(Inherit.__type, "."))
				Parents[Name] = Parents[Name] or Inherit
			end
			
			return Parents
		end;
		
		__inherited = function(_, Derived) 
			local Inherited = {}
			for Index, Parent in ipairs(Derived.__inherits) do
				Inherited[Parent.__type] = true
				for Grandparent in pairs(Parent.__inherited or {}) do
					Inherited[Grandparent] = true
				end
			end
			return Inherited
		end;
		
		__members = function(_,_)
			return {}
		end;
		
		__instancecolor = function()
			return setmetatable({}, {__mode = "k"})
		end;
		
		__colorizedinstanceid = function()
			return setmetatable({}, {__mode = "k"})
		end;
		
		__instanceid = function(_,_)
			return setmetatable({}, {__mode="k"})
		end;
		
		__toid = function(_, Derived)
			return function(Instance, Colorized)
				assert(Instance ~= nil)
				local AsString = (
					(
						Colorized 
						and Derived.__colorizedinstanceid[Instance] 
						or Derived.__instanceid[Instance]
					) 
					or "ID Disabled"
				):gsub("0x",Derived.__type ..": 0x")
				return AsString
			end
		end;
		
		__getcolor = function(_, Derived)
			return function(Instance)
				return Derived.__instancecolor[Instance]
			end
		end;
		
		__pretty = function(_, Derived)
			return function(Instance, Flags)
				local AsString = (Derived.__toid(Instance, Flags.Colorized) or "ID Disabled"):gsub("0x", Derived.__type ..": 0x")
				return AsString
			end
		end;
		
		__trace = function(_)
			return {
				enabled = false;
				filter = "skip";
				follow = {};
				skip = {};
				shallow = {};
			}
		end
	},
	require"Moonrise.OOP.Class.Linker"
)
