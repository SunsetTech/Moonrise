local OOP = require"Moonrise.OOP"
local Base = require"Moonrise.Test.Case.Base"
local Result = require"Moonrise.Test.Result"

---@class Moonrise.Test.Case.Series: Moonrise.Test.Case.Base
---@field public Children Moonrise.Test.Case.Base[]
---@overload fun(Name: string, Children: Moonrise.Test.Case.Base[]): Moonrise.Test.Case.Series
local Series = OOP.Declarator.Shortcuts(
	"Moonrise.Test.Case.Series", {
		Base
	}
)

---@param Instance Moonrise.Test.Case.Series
---@param Name string
---@param Children Moonrise.Test.Case.Base[]
function Series:Initialize(Instance, Name, Children)
		Base:Initialize(Instance, Name)
	Instance.Children = Children
end

---@param Output Moonrise.Stream.Base
---@param Arguments any[]
---@return Moonrise.Test.Result
function Series:Run(Output, Arguments)
	Arguments = Arguments or {}
	local ChildResults = {}
	local AllSucceeded = true
	for Index, Child in pairs(self.Children) do
		local ChildResult = Child:Run(
			Output,
			(table.unpack or unpack)(Arguments[Index] or {})
		)
		table.insert(ChildResults, ChildResult)
		AllSucceeded = AllSucceeded and ChildResult.Success
	end
	return Result(self.Name, AllSucceeded, ChildResults)
end

return Series
