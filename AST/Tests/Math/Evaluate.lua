---@diagnostic disable:trailing-space

local Pretty = require"Moonrise.Tools.Pretty"
local OOP = require"Moonrise.OOP"

---@param NodeRegistry Moonrise.AST.Registry
---@param Root Moonrise.AST.Node
---@result  number Result
local function Evaluate(NodeRegistry, Root)
	local Result
	if OOP.Reflection.Type.Of(NodeRegistry:Get"Exponentiation", Root) then
		Result = (
			Evaluate(NodeRegistry, Root:GetElement"LHS")
			^ Evaluate(NodeRegistry, Root:GetElement"RHS")
		)
	elseif OOP.Reflection.Type.Of(NodeRegistry:Get"AdditionSubtraction", Root) then
		local LHS = Evaluate(NodeRegistry, Root:GetElement"LHS")
		local Pattern = Root:GetElement"Pattern"
		local RHS = Evaluate(NodeRegistry, Root:GetElement"RHS")
		if Pattern == "+" then
			Result = LHS + RHS
		elseif Root:GetElement"Pattern" == "-" then
			Result = LHS - RHS
		end
	elseif OOP.Reflection.Type.Of(NodeRegistry:Get"MultiplicationDivision", Root) then
		local LHS = Evaluate(NodeRegistry, Root:GetElement"LHS")
		local Pattern = Root:GetElement"Pattern"
		local RHS = Evaluate(NodeRegistry, Root:GetElement"RHS")
		if Pattern == "*" then
			Result = LHS * RHS
		elseif Pattern == "/" then
			Result = LHS / RHS
		end
	elseif OOP.Reflection.Type.Of(NodeRegistry:Get"Negation", Root) then
		Result = -Evaluate(NodeRegistry, Root:GetElement"RHS")
	elseif OOP.Reflection.Type.Of(NodeRegistry:Get"SubExpression", Root) then
		Result = Evaluate(NodeRegistry, Root:GetElement"Inner")
	elseif OOP.Reflection.Type.Of(NodeRegistry:Get"Number", Root) then
		Result = tonumber(Root.Elements[1])
	end
	print(Pretty.ToString(
		Root,{
			Multiline = true;
			SkipCache = false;
			SkipRootBookends = false;
			Colorized = true;
			ObjectMode = "Print";
			SkipNumericKeys = false;
		}
	) .." = ".. tostring(Result))
	return Result
end
return Evaluate
