---@diagnostic disable:trailing-space
local OOP = require"Moonrise.OOP"
local Transform = require"Moonrise.Adapt.Transform"
local Sugars = require"Moonrise.Adapt.Sugars"
local Lenses = require"Moonrise.AST.Lenses"
local Compose; Compose = {
	---@param Pattern Adapt.Transform.Base
	---@param Bookend Adapt.Transform.Base?
	---@return Adapt.Transform.Sequence
	Centered = function(Pattern, Bookend)
		Bookend = Bookend or Transform.Jump"__Ignore"
		return Transform.Sequence{Bookend, Pattern, Bookend}
	end;
	
	---@param String string
	---@param ValidNameCharacter Adapt.Transform.Base?
	---@return Adapt.Transform.Without
	Keyword = function(String, ValidNameCharacter)
		ValidNameCharacter = ValidNameCharacter or Transform.Jump"__ValidNameCharacter"
		return Transform.Sequence{
			Transform.String(String), 
			Transform.Lookahead("Negative", ValidNameCharacter)
		} / Lenses.Flat
	end;
	
	Array = function(Element, Separator, Rest, Ignore, RequireMultiple)
		return Transform.Grammar{
			Element = Element;
			Rest = Rest or Transform.Jump"Element";
			Separator = Separator;
			Ignore = Ignore or Transform.Jump"__Ignore";
			Transform.Sequence{
				Transform.Jump"Ignore";
				Transform.Jump"Element";
				Transform.Jump"Ignore";
				(
					RequireMultiple 
					and Transform.Atleast(
						1, Transform.Sequence{
							Transform.Jump"Separator";
							Transform.Jump"Ignore";
							Transform.Jump"Rest";
							Transform.Jump"Ignore";
						}
					)
					or Transform.All(
						Transform.Sequence{
							Transform.Jump"Separator";
							Transform.Jump"Ignore";
							Transform.Jump"Rest";
							Transform.Jump"Ignore";
						}
					)
				);
			} / Lenses.Array;
		};
	end;
	
	Optional = function(Pattern)
		return Sugars.Optional(Pattern) / Lenses.Optional
	end;
	
	---@param Registry Moonrise.AST.Registry
	---@param Fields string[]
	Union = function(Registry, Fields)
		local Jumps, Types = {}, {}
		for _, Field in ipairs(Fields) do
			table.insert(Jumps, Transform.Jump(Field))
			table.insert(Types, Registry:SubType(Field))
		end
		return Transform.Select(Jumps) / Lenses.Classify(Types)
	end;
	
	---@alias AST.Compose.Subclasses.Field {[1]: string, [2]: Adapt.Transform.Base | AST.Compose.Subclasses.Fields, [3]: Adapt.Transform.Grammar?}
	---@alias AST.Compose.Subclasses.Fields AST.Compose.Subclasses.Field[]
	---@param ClassRegistry Moonrise.AST.Registry
	---@param Fields AST.Compose.Subclasses.Fields
	---@param Root Adapt.Transform.Grammar?
	---@return Adapt.Transform.Grammar
	Subclasses = function(ClassRegistry, Fields, Root)
		Root = Root or Transform.Grammar{}
		local Jumps, Types = {}, {}
		for _, Field in ipairs(Fields) do
			local Key = Field[1]
			local Value = Field[2]
			local FieldRoot = Field[3] or Transform.Grammar{}
			table.insert(Types, ClassRegistry:SubType(Key))
			table.insert(Jumps, Transform.Jump(Key))
			if OOP.Reflection.Type.Of(Transform.Base, Value) then
				FieldRoot.Children[1] = Value / ClassRegistry:Lens(Key)
				Root.Children[Key] = FieldRoot
			else
				Root.Children[Key] = Compose.Subclasses(ClassRegistry:SubRegistry(Key), Value, FieldRoot)
			end
		end
		Root.Children[1] = Transform.Select(Jumps) / Lenses.Classify(Types)
		return Root
	end;

	Operators = require"Moonrise.AST.Compose.Operators";
	Iterated = require"Moonrise.AST.Compose.Iterated";
	Tokenized = require"Moonrise.AST.Compose.Tokenized";
}; return Compose;
