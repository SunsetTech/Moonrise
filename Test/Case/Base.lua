local OOP = require"Moonrise.OOP"

---@class Moonrise.Test.Case.Base
---@field public Name string
---@overload fun(Name: string): Moonrise.Test.Case.Base
local Base = OOP.Declarator.Shortcuts"Moonrise.Test.Case.Base"

---@param Instance Moonrise.Test.Case.Base
---@param Name string
function Base:Initialize(Instance, Name)
	Instance.Name = Name
end

---@param ... unknown
---@return Moonrise.Test.Result
function Base:Run(Output, ...)
	error"Not implemented"
end

return Base
