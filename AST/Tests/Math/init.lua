---@diagnostic disable:trailing-space
local AutoIndenter = require"Moonrise.Object.AutoIndenter"
local Stream = require"Moonrise.Stream"
local Adapt = require"Moonrise.Adapt"
local Transform = Adapt.Transform
local Lenses = require"Moonrise.AST.Lenses"
local Registry = require"Moonrise.AST.Registry"
local Operators = require"Moonrise.AST.Operators";
local Sugars = require"Moonrise.Adapt.Sugars";
local Evaluate = require"Evaluate";

local NodeRegistry = Registry"Tests.LHS"
local LHS = Lenses.LHS(nil, "Tests.LHS")

local Expressions = {
	Transform.Jump"SubExpression";
	Transform.Jump"Number";
}

local ExpressionTypes = {
	NodeRegistry:Get"SubExpression";
	NodeRegistry:Get"Number";
}

local Grammar = Transform.Grammar{
	__Ignore = Sugars.Optional(
		Transform.Atleast(1, Transform.Set"\n\t ") 
		/ Lenses.Joined
	) / Lenses.Optional;
	
	Number = (
		Transform.Atleast(1, Transform.Range("0", "9")) 
		/ Lenses.Joined
	) / Lenses.Node(NodeRegistry:Get"Number");
	
	
	Transform.Jump"Expression";
}

Operators.PushRightRecursive(
	NodeRegistry, Grammar, "Exponentiation",
	Transform.String"^", 
	Expressions, ExpressionTypes
);

Operators.PushUnary(
	NodeRegistry, Grammar, "Negation",
	Transform.String"-",
	Expressions, ExpressionTypes
);

Operators.PushLeftRecursive(
	NodeRegistry, Grammar, "MultiplicationDivision",
	LHS,
	Transform.Set"*/", 
	Expressions, ExpressionTypes
);

Operators.PushLeftRecursive(
	NodeRegistry, Grammar, "AdditionSubtraction",
	LHS,
	Transform.Set"+-", 
	Expressions, ExpressionTypes
);

Grammar.Children.SubExpression = Operators.Wrapped(
	NodeRegistry:Get"SubExpression", 
	Transform.String"(", 
	Expressions, ExpressionTypes, 
	Transform.String")"
);

Grammar.Children.Expression = Transform.Select(Expressions) / Lenses.Classify(ExpressionTypes);

---@param InputPath string
---@param OutputPath string
---@return boolean
---@return string
local function Main(InputPath, OutputPath, Debug)
	local DebugBuffer
	if Debug and (Debug:lower() == "true") then
		DebugBuffer = AutoIndenter(Stream.IO"out", "  ")
		DebugBuffer:Write(InputPath .." -> ".. OutputPath)
	end
	local DebugCache, DebugMentioned = {}, {}
	local ReadBuffer = Stream.File(InputPath or error"Supply input path", "r")
	local ReadSuccess, Result = Adapt.Process(
		Grammar, "Raise", ReadBuffer, nil, nil,
		DebugBuffer, {
			SkipCache = false;
			SkipNumericKeys = false;
			SkipRootBookends = false;
			Colorized = true;
			Multiline = true;
			ObjectMode = "Mention";
		}, DebugCache, DebugMentioned
	)
	if ReadSuccess then
		Result = Evaluate(NodeRegistry, Result)
	end
	return ReadSuccess, "Result: ".. tostring(Result)
end

return Main
