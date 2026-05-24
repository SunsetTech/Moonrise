---@diagnostic disable:trailing-space
local UniqueKey = require"Moonrise.Structure.UniqueKey"
local Copy = require"Moonrise.Tools.Copy"

---@alias AST.Lenses.SymbolTable.State nil | "Incomplete" | "Complete"
---@alias AST.Lenses.SymbolTable.Stack table<string, AST.Lenses.SymbolTable.State>[]

---@param CurrentState Adapt.Execution.State
---@param Inherits table[]
---@param Stack AST.Lenses.SymbolTable.Stack
---@param Name string
---@return AST.Lenses.SymbolTable.State
local function FindDeclaration(CurrentState, Inherits, Stack, Name)
	if Inherits then
		for _, Inherit in ipairs(Inherits) do
			local InheritStack = CurrentState:GetData(Inherit.StackKey) or {Inherit.BuiltIns, {}}
			local Value = FindDeclaration(CurrentState, Inherit.Inherits, InheritStack, Name)
			if Value then
				return Value
			end
		end
	end
	for _, Scope in pairs(Stack) do
		local Value = Scope[Name]
		if Value then
			return Value
		end
	end
end

local function SymbolTable(Namespace, Inherits, StackKey, IncompleteStackKey)
	Namespace = Namespace or "<Anonymous>"
	StackKey = StackKey or UniqueKey(Namespace ..".Stack")
	IncompleteStackKey = IncompleteStackKey or UniqueKey(Namespace ..".Incomplete")
	---@type table<string, AST.Lenses.SymbolTable.State>
	local BuiltIns = {}
	---@param CurrentState Adapt.Execution.State
	---@return AST.Lenses.SymbolTable.Stack
	local function GetStack(CurrentState)
		return CurrentState:GetData(StackKey) or {BuiltIns,{}}
	end

	---@param CurrentState Adapt.Execution.State
	---@param Name string
	---@param State AST.Lenses.SymbolTable.State?
	local function AddDeclaration(CurrentState, Name, State)
		State = State or "Complete"
		local Stack = GetStack(CurrentState)
		Stack = Copy.Table(Stack)
		Stack[#Stack][Name] = State
		CurrentState:SetData(StackKey, Stack)
	end
	
	---@param CurrentState Adapt.Execution.State
	---@param Name string
	local function PushIncomplete(CurrentState, Name)
		local IncompleteStack = CurrentState:GetData(IncompleteStackKey) or {}
		IncompleteStack = Copy.Table(IncompleteStack)
		table.insert(IncompleteStack, Name)
		CurrentState:SetData(IncompleteStackKey, IncompleteStack)
	end
	---@param CurrentState Adapt.Execution.State
	local function PopIncomplete(CurrentState)
		local IncompleteStack = CurrentState:GetData(IncompleteStackKey) or {}
		IncompleteStack = Copy.Table(IncompleteStack)
		local Name = table.remove(IncompleteStack)
		CurrentState:SetData(IncompleteStackKey, IncompleteStack)
		return Name
	end
	return {
		StackKey = StackKey;
		IncompleteStackKey = IncompleteStackKey;
		BuiltIns = BuiltIns;
		Inherits = Inherits;
		BuiltIn = function(Name)
			BuiltIns[Name] = "Complete"
		end;
		---@type Adapt.Transform.Lens.Definition
		New = {
			Raise = function (Recurse, _, _, CurrentState)
				local Success, Result = Recurse()
				if Success then
					local Stack = GetStack(CurrentState)
					--if FindDeclaration(CurrentState, Inherits, Stack, Result) == nil then
						AddDeclaration(CurrentState, Result)
						return true, Result
					--end
				end
				return false
			end;
			
			Lower = function (Recurse, _, Argument, CurrentState)
				local Stack = GetStack(CurrentState)
				if FindDeclaration(CurrentState, Inherits, Stack, Argument) == nil then
					AddDeclaration(CurrentState, Argument)
					return Recurse()
				end
				return false
			end;
		};
		
		---@type Adapt.Transform.Lens.Definition
		Start = {
			Raise = function (Recurse, _, _, CurrentState)
				local Success, Result = Recurse()
				if Success then
					local Stack = GetStack(CurrentState)
					--if FindDeclaration(CurrentState, Inherits, Stack, Result) == nil then
						PushIncomplete(CurrentState, Result)
						AddDeclaration(CurrentState, Result, "Incomplete")
						return true, Result
					--end
				end
			end;
			
			Lower = function (Recurse, _, Argument, CurrentState)
				local Stack = GetStack(CurrentState)
				--if FindDeclaration(CurrentState, Inherits, Stack, Argument) == nil then
					PushIncomplete(CurrentState, Argument)
					AddDeclaration(CurrentState, Argument, "Incomplete")
					return Recurse()
				--end
			end;
		};
		
		---@type Adapt.Transform.Lens.Definition
		Finish = {
			Raise = function (Recurse, _, _, CurrentState)
				local Success, Result = Recurse()
				if Success then
					local Stack = GetStack(CurrentState)
					local Name = PopIncomplete(CurrentState)
					if FindDeclaration(CurrentState, Inherits, Stack, Name) == "Incomplete" then
						AddDeclaration(CurrentState, Name)
						return true, Result
					end
				end
				return false
			end;
			
			Lower = function (Recurse, _, Argument, CurrentState)
				local Stack = GetStack(CurrentState)
				if FindDeclaration(CurrentState, Inherits, Stack, Argument) == "Incomplete" then
					AddDeclaration(CurrentState, Argument)
					return Recurse()
				end
				return false
			end;
		};
		
		---@type Adapt.Transform.Lens.Definition
		Extant = {
			Raise = function (Recurse, _, _, CurrentState)
				local Success, Result = Recurse()
				if Success then
					local Stack = GetStack(CurrentState)
					local State = FindDeclaration(CurrentState, Inherits, Stack, Result)
					if State then
						return true, Result
					end
				end
				return false
			end;
			
			Lower = function (Recurse, _, Argument, CurrentState)
				local Stack = GetStack(CurrentState)
				local State = FindDeclaration(CurrentState, Inherits, Stack, Argument)
				if State then
					return Recurse()
				end
				return false
			end;
		};
		
		Scope = function(Replace)
			---@type Adapt.Transform.Lens.Definition
			return {
				Raise = function (Recurse, _, _, CurrentState)
					local OldStack = GetStack(CurrentState)
					local NewStack
					if Replace then
						NewStack = {{}}
					else
						NewStack = Copy.Table(OldStack)
					end
					table.insert(NewStack, {})
					CurrentState:SetData(StackKey, NewStack)
					local Success, Result = Recurse()
					if Success then
						CurrentState:SetData(StackKey, OldStack)
					end
					return Success, Result
				end;
				
				Lower = function (Recurse, _, _, CurrentState)
					local OldStack = GetStack(CurrentState)
					local NewStack
					if Replace then
						NewStack = {{}}
					else
						NewStack = Copy.Table(OldStack)
					end
					table.insert(NewStack, {})
					CurrentState:SetData(StackKey, NewStack)
					local Success, Result = Recurse()
					if Success then
						CurrentState:SetData(StackKey, OldStack)
					end
					return Success, Result
				end;
			}
		end;
	};
end;

return SymbolTable
