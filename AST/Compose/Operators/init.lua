---@diagnostic disable:trailing-space
--- NOTE: I wrote the original code many years ago, I no longer understand why it does what it does but it works and prevents combinatorial explosion in the generated rules
local Table = require"Moonrise.Tools.Table"
local Transform = require"Moonrise.Adapt.Transform"
local Iterated = require"Moonrise.AST.Compose.Iterated"
local Operand = require"Moonrise.AST.Compose.Operators.Operand"
local Binary = require"Moonrise.AST.Compose.Operators.Binary"
local Unary = require"Moonrise.AST.Compose.Operators.Unary"
local Lenses = require"Moonrise.AST.Lenses"
local Copy = require"Moonrise.Tools.Copy"
local OOP = require"Moonrise.OOP"

---@param Name string
---@param Type string
---@param OpsA string[]
local function Debug(Name,Type,Before,Anchor)
	print(
		("%s is a %s op. It allows any of (%s) to group first. it is anchored by (%s, Unary)"):format(
			Name,Type,table.concat(Before,", "),table.concat(Anchor,", ")
		)
	)
end

---@class Moonrise.AST.Compose.Operators: Adapt.Transform.Dynamic
---@field TypeRegistry Moonrise.AST.Registry
---@field LHS Moonrise.AST.Lenses.LHS
---@field OperatorList Moonrise.AST.Compose.Operators.Definition[]
---@field OperandTargets string[]
---@field OperandTypes unknown[]
local Operators = OOP.Declarator.Shortcuts(
	"Moonrise.AST.Compose.Operators", {
		Transform.Dynamic
	}
)

---@class Moonrise.AST.Compose.Operators.Associativity
Operators.Associativity = {
	Left = "Left",
	Right = "Right",
	Unary = "Unary"
}

---@param Instance Moonrise.AST.Compose.Operators
---@param TypeRegistry Moonrise.AST.Registry
---@param LHS Moonrise.AST.Lenses.LHS
---@param OperatorList Moonrise.AST.Compose.Operators.Definition[]
---@param OperandTargets string[]
---@param OperandTypes unknown[]
function Operators:Initialize(Instance, TypeRegistry, LHS, OperatorList, OperandTargets, OperandTypes)
	Instance.TypeRegistry = TypeRegistry
	Instance.LHS = LHS
	Instance.OperatorList = OperatorList
	Instance.OperandTargets = OperandTargets
	Instance.OperandTypes = OperandTypes
		Transform.Dynamic:Initialize(Instance, TypeRegistry, LHS, "omitted", OperandTargets, "omitted")
end

---@class Moonrise.AST.Compose.Operators.Definition
---@field public Group string;
---@field public Associativity "Left" | "Right" | "Unary
---@field public Pattern Adapt.Transform.Base

---@return Adapt.Transform.Grammar
function Operators:Generate() --Everything tries to match itself last to ensure that things are matched in the correct order
	local UnaryRegistry = self.TypeRegistry:SubRegistry"Unary"
	local LeftRecursiveRegistry = self.TypeRegistry:SubRegistry"LeftRecursive"
	local RightRecursiveRegistry = self.TypeRegistry:SubRegistry"RightRecursive"
	local StopTypes = Table.ShallowCopy(self.OperandTypes)
	table.insert(StopTypes, UnaryRegistry.Base)
	local Grammar = Transform.Grammar{}
	local Into = Grammar
	local Chain = Transform.Grammar{
		Set = Transform.Select{};
		Transform.Success(false);
	};
	local Names = {
		Left = {};
		Right = {};
		Unary = {};
		Binary = {};
	}
	local Types = {
		Unary = {};
		Binary = {};
	}
	---@param NodeRegistry Moonrise.AST.Registry
	---@param Category string
	---@param JumpName string
	local function Push(NodeRegistry, Category,JumpName)
		table.insert(Names[Category],JumpName) --- NOTE: no need to make a copy because we're the only reference holder
		
		Types[Category] = Table.ShallowCopy(Types[Category]) --- NOTE: Need to make a copy because Lenses.Classify hold a reference to it's argument
		table.insert(Types[Category], NodeRegistry:SubType(JumpName))
	end
	
	local function PushBinary(NodeRegistry, Category, JumpName)
		Push(NodeRegistry, "Binary", JumpName)
		table.insert(Names[Category], JumpName)
		Chain.Children.Set = Chain.Children.Set + Transform.Jump(JumpName)
		Chain.Children[1] = Jump"Set" / Lenses.Classify(Types.Binary)
	end

	local function CreateBinary(JumpName, Operator)
		local NodeType = LeftRecursiveRegistry:SubType(JumpName)
		Debug(JumpName,"left binary",Names.Binary,self.OperandTargets)
		Into.Children[JumpName] = Binary(
			NodeType,
			self.LHS,
			Operator.Pattern,
			Iterated(
				self.LHS,
				Operand(self.OperandTargets, self.OperandTypes, "Unary", UnaryRegistry.Base),
				Copy.Value(Chain)
			) / Lenses.Recursive(StopTypes)
		)
	end

	Into.Children.Unary = Transform.Grammar{
		Set = Transform.Select{};
		Transform.Success(false);
	};
	
	for _,Operator in pairs(self.OperatorList) do
		if (Operator.Associativity == Operators.Associativity.Unary) then
			local JumpName = "Unary-".. Operator.Group
			local NodeType = UnaryRegistry:SubType(JumpName)
			Push(UnaryRegistry, "Unary", JumpName);
			Into.Children.Unary.Children.Set = Into.Children.Unary.Children.Set + Transform.Jump(JumpName)
			Into.Children.Unary.Children[1] = Transform.Jump"Set" / Lenses.Classify(Table.ShallowCopy(Types.Unary))
			Debug(JumpName,"unary",Names.Binary,self.OperandTargets)
			Into.Children[JumpName] =
				Unary(
					NodeType,
					Operator.Pattern,
					Iterated(
						self.LHS,
						Operand(self.OperandTargets, self.OperandTypes, "Unary", UnaryRegistry.Base),
						Copy.Value(Chain) --Then allow high precedent binary ops to try and match first
					) / Lenses.Recursive(StopTypes)
				)
		elseif (Operator.Associativity == Operators.Associativity.Right) then
			local JumpName = "RightBinary-".. Operator.Group
			PushBinary(RightRecursiveRegistry, "Right", JumpName)
			CreateBinary(JumpName, Operator)	
		elseif (Operator.Associativity == Operators.Associativity.Left) then
			local JumpName = "LeftBinary-".. Operator.Group
			CreateBinary(JumpName, Operator)
			PushBinary(LeftRecursiveRegistry, "Left", JumpName)
		end
	end
	Into.Children.Math = Iterated(
		self.LHS,
		Operand(self.OperandTargets, self.OperandTypes, "Unary", UnaryRegistry.Base),
		Copy.Value(Chain)
	) / Lenses.Recursive(StopTypes)
	Into.Children[1] = Transform.Jump"Math"
	return Grammar
end

Operators.__pretty = Transform.Dynamic.__pretty

return Operators
