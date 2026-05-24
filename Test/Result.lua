local OOP = require"Moonrise.OOP"

---@class Moonrise.Test.Result
---@field public Name string
---@field public Success boolean
---@field public Children Moonrise.Test.Result[]?
---@overload fun(Name: string, Success: boolean, Children: Moonrise.Test.Result[]?): Moonrise.Test.Result
local Result = OOP.Declarator.Shortcuts"Moonrise.Test.Result"

---@param Instance Moonrise.Test.Result
---@param Name string
---@param Success boolean
---@param Children Moonrise.Test.Result[]?
function Result:Initialize(Instance, Name, Success, Children)
	Instance.Name = Name
	Instance.Success = Success
	Instance.Children = Children
end

return Result
