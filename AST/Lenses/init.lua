---@diagnostic disable:trailing-space
local UniqueKey = require"Moonrise.Structure.UniqueKey"
local Null = require"Moonrise.Object.Null"
local OOP = require"Moonrise.OOP"
local Wrapper = require"Moonrise.Adapt.Transform.Select.Wrapper"
local Stream = require"Moonrise.Stream"
local Process = require"Moonrise.Adapt.Process"
local Execution = require"Moonrise.Adapt.Execution"
local Named = require"Moonrise.AST.Named"
local Pretty = require"Moonrise.Tools.Pretty"
local Array = require"Moonrise.Tools.Array"
local Terminal = require"Moonrise.Tools.Terminal"

local function GetMatched(CurrentState, StartByte)
	local StopByte = CurrentState.Buffer:At()
	if StopByte <= StartByte then
		return ""
	end
	local Length = StopByte-StartByte
	CurrentState.Buffer:Goto(StartByte)
	local Read = CurrentState.Buffer:Read(Length)
	return Read
end

---@param MethodName Adapt.Method
---@param Node Adapt.Transform.Base
---@param Argument any
---@param CurrentState Adapt.Execution.State
local function DebugEnter(MethodName, Node, Argument, CurrentState)
	CurrentState.DebugBuffer:AddLine"("
	if type(Argument) == "string" then
		Pretty.Any(Argument:gsub("\n","\\n"), CurrentState.DebugBuffer)
	else
		Pretty.Any(Argument, CurrentState.DebugBuffer, CurrentState.DebugFlags, CurrentState.DebugCache, CurrentState.DebugMentioned)
	end
	if MethodName == "Raise" then
		CurrentState.DebugBuffer:Write(
			([[ @ %i "%s"]]):format(
				CurrentState:Position(),
				(
					CurrentState.DebugFlags.Colorized
					and Terminal.Format(
						---@diagnostic disable-next-line:param-type-mismatch
						(CurrentState:Peek(6) or "?"):gsub("\n","\\n"), 
						{Terminal.Color.FG.Yellow}
					)
					---@diagnostic disable-next-line:param-type-mismatch
					or (CurrentState:Peek(6) or ""):gsub("\n","\\n")
				)
			)
		)
	end
	CurrentState.DebugBuffer:Write") -> "
	CurrentState.DebugBuffer:Write(MethodName)
	CurrentState.DebugBuffer:Write" "
	CurrentState.DebugBuffer:Write(CurrentState.NameMap[Node])
	CurrentState.DebugBuffer:Write"("
	Pretty.Any(Node, CurrentState.DebugBuffer, CurrentState.DebugFlags, CurrentState.DebugCache, CurrentState.DebugMentioned)
	CurrentState.DebugBuffer:Write")"
	CurrentState.DebugBuffer:AdjustIndentation(1)
end

---@param MethodName Adapt.Method
---@param Node Adapt.Transform.Base
---@param Argument any
---@param Success boolean
---@param Result any
---@param ResultFrame Adapt.Execution.State.Frame
---@param CurrentState Adapt.Execution.State
local function DebugExit(MethodName, Node, Argument, Success, Result, ResultFrame, CurrentState)
	CurrentState.DebugBuffer:AdjustIndentation(-1)
	CurrentState.DebugBuffer:AddLine"("
	if Success then
		CurrentState.DebugBuffer:Write(Terminal.Format("success", {Terminal.Color.FG.Green}))
	else
		CurrentState.DebugBuffer:Write(Terminal.Format("failure", {Terminal.Color.FG.Red}))
	end
	if type(Result) == "string" then
		---@cast Result string
		Result = Result:gsub("\n","\\n")
	end
	CurrentState.DebugBuffer:Write", "
	Pretty.Any(
		Result,
		CurrentState.DebugBuffer,
		CurrentState.DebugFlags,
		CurrentState.DebugCache,
		CurrentState.DebugMentioned
	)
	CurrentState.DebugBuffer:Write") <- "
	CurrentState.DebugBuffer:Write(MethodName)
	CurrentState.DebugBuffer:Write" "
	CurrentState.DebugBuffer:Write(CurrentState.NameMap[Node])
	CurrentState.DebugBuffer:Write"("
	Pretty.Any(
		Node,
		CurrentState.DebugBuffer,
		CurrentState.DebugFlags,
		CurrentState.DebugCache,
		CurrentState.DebugMentioned
	)
	CurrentState.DebugBuffer:Write") <- "
	if MethodName == "Raise" then
		local Read = GetMatched(CurrentState, ResultFrame.Translation.At):gsub("\n","\\n")
		CurrentState.DebugBuffer:Write[["]]
		CurrentState.DebugBuffer:Write(
			Terminal.Format(
				Pretty.ToString(
					Read,
					CurrentState.DebugFlags,
					"",
					CurrentState.DebugCache,
					CurrentState.DebugMentioned
				),{
					Terminal.Color.FG.Blue
				}
			)
		)
		CurrentState.DebugBuffer:Write[["]]
	else
		if type(Argument) == "string" then
			---@cast Argument string
			Argument = Argument:gsub("\n","\\n")
		end
		CurrentState.DebugBuffer:Write", "
		Pretty.Any(
			Argument,
			CurrentState.DebugBuffer,
			CurrentState.DebugFlags,
			CurrentState.DebugCache,
			CurrentState.DebugMentioned
		)
	end
end

local function DebugPrint(Recurse, MethodName, Node, Argument, CurrentState)
	if CurrentState.DebugBuffer and not CurrentState.IgnoreDebug[Node] then
		DebugEnter(MethodName, Node, Argument, CurrentState)
	end
	
	local Success, Result, _, ResultFrame = Recurse()
	
	if CurrentState.DebugBuffer and not CurrentState.IgnoreDebug[Node] then
		DebugExit(MethodName, Node, Argument, Success, Result, ResultFrame, CurrentState)
	end
	return Success, Result
end



local Lenses; Lenses = {
	Replace = function(LHS, RHS)
		assert(type(LHS) == "string" and type(RHS) == "string", "Both LHS and RHS must be a string")
		---@type Adapt.Transform.Lens.Definition
		return {
			Raise = function (Recurse)
				local Success, Result = Recurse()
				if Success and Result == LHS then
					return true, RHS
				end
				return false
			end;
			Lower = function (Recurse, _, Argument)
				if Argument == RHS then
					local Success, Result = Recurse(LHS)
					return Success, Result
				end
				return false
			end;
			__DebugName = "Moonrise.AST.Lenses.Replace(".. Pretty.ToString(LHS) ..", ".. Pretty.ToString(RHS) ..")"
		};
	end;
	
	---@type Adapt.Transform.Lens.Definition
	Optional = {
		Raise = function(Recurse)
			local Success, Result = Recurse()
			if Success then
				---@cast Result {[1]: any}
				return true, Result[1] or Null
			else
				return false
			end
		end;
		Lower = function(Recurse, _, Argument)
			if Argument == Null
			then Argument = nil
			end
			local Success, Result = Recurse(Execution.Bubble.Form(Argument))
			return Success, Result
		end;
		__DebugName = "Adapt.Lenses.Optional";
	};
	
	---@type Adapt.Transform.Lens.Definition
	Flat = {
		Raise = function(Recurse, Pattern, _, CurrentState)
			-- TODO: what we could do is just read the matched span from the read buffer
			--- NOTE: Extract parse tree
			local Start = CurrentState:Position()
			local Success = Recurse()
			if Success then
				local End = CurrentState:Position()
				local Length = End - Start
				CurrentState:Goto(Start)
				local Read = CurrentState:Read(Length)
				return true, Read
			else
				return false, nil
			end
		end;
			
		Lower = function(_, Pattern, Argument, CurrentState) 
			-- TODO: what we could do instead of lowering is simply write the argument, but that doesn't propagate constraints but we could theoretically extract them from the Raise portion
			local ReadBuffer = Stream.String(Argument)
			-- NOTE: Raise the Argument to validate and extract parse tree
			local Success, Result = Process(
				CurrentState.Root, "Raise", ReadBuffer, nil, Pattern,
				CurrentState.DebugBuffer, CurrentState.DebugFlags, CurrentState.DebugCache, CurrentState.DebugMentioned, CurrentState.IgnoreDebug,
				CurrentState.NameMap, CurrentState.JumpMap,
				true
			)
			if Success and (ReadBuffer:At() > #Argument) then
				--- NOTE: Write the raised parse tree
				local Success, Result = Execution.Recurse(CurrentState, "Lower", Pattern, Result)
				return Success, Result
			else
				return false
			end
		end;
		
		__DebugName = "Adapt.Lenses.Flat";
	};
	
	---@type Adapt.Transform.Lens.Definition
	Equal = {
		Raise = function (Recurse)
			local Success, Result = Recurse()
			if Success and (Result[1] == Result[2]) then
				return Success, Result[1]
			end
			return false
		end;
		Lower = function (Recurse, _, Argument)
			local Success, Result = Recurse{Argument, Argument}
			return Success, Result
		end;
		__DebugName = "Moonrise.AST.Lenses.Equal";
	};
	
	Recursive = function(StopTypes, SkipTypes)
		---@type Adapt.Transform.Lens.Definition
		return {
			Raise = function(Recurse)
				local Success, Result = Recurse()
				if Success then
					return true, Result[3]
				end;
				return false
			end;
			Lower = function(Recurse, _, Argument)
				local Original = {
					[1] = nil;
					[2] = Execution.Bubble.Form();
					[3] = Argument;
				}
				Original[1] = Unzip(StopTypes, SkipTypes, Original[3], Original[2])
				local Success, Result = Recurse(Original)
				return Success, Result
			end;
			__DebugName = "Moonrise.AST.Lenses.Recursive";
		}
	end;
	
	Wrapped = {
		Named = function(IndexNames)
			---@type Adapt.Transform.Lens.Definition
			return {
				Raise = function(Recurse, Node, Argument, CurrentState)
					local Success, Result = Recurse()
					if Success then
						---@cast Result Adapt.Transform.Select.Wrapper
						return true, Result.Value
					end
					return false
				end;
				Lower = function(Recurse, Node, Argument, CurrentState)
					if not OOP.Reflection.Type.Of(Named, Argument) then
						return false
					end
					---@cast Argument Moonrise.AST.Named
					for Index, Name in pairs(IndexNames) do
						if Argument.Name == Name then
							local Success, Result = Recurse(Wrapper(Index, Argument))
							return Success, Result
						end
					end
					return false
				end;
				__DebugName = "Moonrise.AST.Lenses.Unwrap{".. table.concat(IndexNames, ", ") .."}";
			}
		end;
	};
	
	---@type Adapt.Transform.Lens.Definition
	Array = {
		Raise = function(Recurse)
			local Success, Result = Recurse()
			if Success then
				local Fixed = {
					{
						Result[1];
						Result[2];
						Result[3];
					}
				}
				
				for _, Element in ipairs(Result[4]) do
					table.insert(Fixed, Element[1])
					table.insert(
						Fixed, {
							Element[2];
							Element[3];
							Element[4];
						}
					)
				end
				return true, Fixed
			end
			return false
		end;

		Lower = function(Recurse, _, Argument)
			local Original = {
				Argument[1][1];
				Argument[1][2];
				Argument[1][3];
				Execution.Bubble.Form();
			}
			Argument = Array.ShallowCopy(Argument)
			table.remove(Argument,1)
			while #Argument > 0 do
				local Separator = table.remove(Argument,1)
				local Group = table.remove(Argument,1)
				table.insert(
					Original[4], {
						Separator;
						Group[1];
						Group[2];
						Group[3];
					}
				)
			end
			local Success, Result = Recurse(Original)
			return Success, Result
		end;

		__DebugName = "Moonrise.AST.Lenses.Array";
	};
	
	---@type Adapt.Transform.Lens.Definition
	Debug = {
		Raise = function(Recurse, Node, Argument, CurrentState)
			local Success, Result = DebugPrint(Recurse, "Raise", Node, Argument, CurrentState)
			return Success, Result
		end;

		Lower = function(Recurse, Node, Argument, CurrentState)
			local Success, Result = DebugPrint(Recurse, "Lower", Node, Argument, CurrentState)
			return Success, Result
		end;

		__DebugName = "Moonrise.AST.Lenses.Debug";
	};
	
	Classify = require"Moonrise.AST.Lenses.Classify";
	LHS = require"Moonrise.AST.Lenses.LHS";
	Named = require"Moonrise.AST.Lenses.Named";
	Node = require"Moonrise.AST.Lenses.Node";
	SymbolTable = require"Moonrise.AST.Lenses.SymbolTable";
}; 

return Lenses
