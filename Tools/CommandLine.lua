---@diagnostic disable:trailing-space
local Process = require"Moonrise.Adapt.Process"
local StringStream = require"Moonrise.Stream.String"
local Grammar = require"Moonrise.Grammar.CommandLine"

---@param In table<string, any>
---@param Key string
---@param Value any
local function SetValue(In, Key, Value)
	Key = Key:lower()
	if In[Key] then
		if (type(In[Key]) == "table") then
			table.insert(In[Key], Value)
		else
			In[Key] = {In[Key], Value}
		end
	else
		In[Key] = Value
	end
end

local CommandLine; CommandLine = {
	GetOptions = {
		---@param ShortOptions table<string,Moonrise.Grammar.CommandLine.Option>?
		---@param LongOptions table<string,Moonrise.Grammar.CommandLine.Option>?
		---@return table
		Constrained = function(ShortOptions, LongOptions)
			local ComposedGrammar = Grammar.Constrained.Grammar(ShortOptions, LongOptions)
			
			local ArgString = table.concat(arg,"<|>") .."<|>"
			
			local _, Result = Process(ComposedGrammar, "Raise", StringStream(ArgString), nil)
			return Result
		end;

		---@return table
		Free = function()
			local Results = {
				Settings = {};
				Arguments = {};
			}
			
			for Index = 1, #arg do
				local Success, Result = Process(Grammar.Free, "Raise", StringStream(arg[Index]))
				if Success then
					local Keys, Value = Result.Key, Result.Value
					if type(Keys) == "table" then
						for _, Key in pairs(Keys) do
							SetValue(Results.Settings, Key, Value or true)
						end
					else
						SetValue(Results.Settings, Keys, Value or true)
					end
				else
					table.insert(Results.Arguments, arg[Index])
				end
			end
			return Results
		end;
	}
}; return CommandLine;
