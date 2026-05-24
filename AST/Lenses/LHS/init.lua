---@diagnostic disable:trailing-space
local UniqueKey = require"Moonrise.Structure.UniqueKey"
local Get = require"Moonrise.AST.Lenses.LHS.Get"
local Set = require"Moonrise.AST.Lenses.LHS.Set"

---@class Moonrise.AST.Lenses.LHS
---@field Set Moonrise.AST.Lenses.LHS.Set
---@field Get Moonrise.AST.Lenses.LHS.Get

---@param Key Moonrise.Structure.UniqueKey?
---@param Namespace string?
---@return Moonrise.AST.Lenses.LHS
local function LHS(Key, Namespace)
	Namespace = Namespace or "<Anonymous>"
	Key = Key or UniqueKey(Namespace ..".LHS")
	---@type Moonrise.AST.Lenses.LHS
	return {
		Set = Set(Key);
		Get = Get(Key)
	}
end;

return LHS
