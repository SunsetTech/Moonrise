---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Stream = require"Moonrise.Stream"

local Test = {}

Test.Case = require"Moonrise.Test.Case"
Test.Result = require"Moonrise.Test.Result"

---@param Name string
---@param Method function
---@return Moonrise.Test.Case.Method
function Test.Passes(Name, Method)
	return 
		Test.Case.Method(
			Name, function(Output, ...)
				local NoError, Passed = pcall(Method, Output, ...)
				if not NoError then
					Output:AddLine(Passed)
				end
				return NoError and Passed
			end
		)
end

---@param Name string
---@param Method function
---@return Moonrise.Test.Case.Method
function Test.Fails(Name, Method)
	return 
		Test.Case.Method(
			Name, function(...)
				local NoError, Passed = pcall(Method, ...)
				return (not NoError) or (not Passed)
			end
		)
end

---@param Name string
---@param Children Moonrise.Test.Case.Base[]
---@return Moonrise.Test.Case.Series
function Test.Series(Name, Children)
	return Test.Case.Series(Name, Children)
end

---@param Case Moonrise.Test.Case.Base
---@param Output Moonrise.Stream.Formatter.Fancy
function Test.Run(Case, Output) -- TODO: rethink this, maybe stream the output?
	Output = Output or Stream.Formatter.Fancy(Stream.IO"out")
	Output:Open(Case.Name)
	local Success = true
	if OOP.Reflection.Type.Of(Test.Case.Series, Case) then
		---@cast Case Moonrise.Test.Case.Series
		for _, Child in pairs(Case.Children) do
			Success = Success and Test.Run(Child, Output)
		end
	else
		---@cast Case Moonrise.Test.Case.Base
		Success = Case:Run(Output).Success
	end
	Output:Close(Success and "✅" or "❌")
	return Success
end

return Test
