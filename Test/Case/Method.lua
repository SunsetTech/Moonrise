local OOP = require"Moonrise.OOP"

local Base = require"Moonrise.Test.Case.Base"
local Result = require"Moonrise.Test.Result"

---@class Moonrise.Test.Case.Method: Moonrise.Test.Case.Base
---@field public Method function
---@overload fun(Name: string, Method: function): Moonrise.Test.Case.Method
local Method = OOP.Declarator.Shortcuts(
	"Moonrise.Test.Case.Method", {
		Base
	}
)

---@param Instance Moonrise.Test.Case.Method
---@param Name string
---@param Method function
function Method:Initialize(Instance, Name, Method)
		Base:Initialize(Instance, Name)
	Instance.Method = Method
end

---@param ... unknown
---@return Moonrise.Test.Result
function Method:Run(Output, ...)
	local Success = self.Method(Output, ...)
	return Result(
		self.Name,
		Success
	)
end

return Method
