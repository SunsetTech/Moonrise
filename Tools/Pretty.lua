---@diagnostic disable:trailing-space
local Stream = require"Moonrise.Stream"
local Formatter = require"Moonrise.Stream.Formatter.Indented"
local OOP = require"Moonrise.OOP"

---@class Tools.Pretty.Any.Flags
---@field Multiline boolean
---@field SkipNumericKeys boolean
---@field SkipRootBookends boolean
---@field SkipCache boolean
---@field ObjectMode "Print" | "Mention"
---@field Colorized boolean
---@field Override (fun(Value: any): Tools.Pretty.Any.Flags) | table<any, Tools.Pretty.Any.Flags>

---@alias Tools.Pretty.Any.Object userdata|table
---@alias Tools.Pretty.Any.Cache table<Tools.Pretty.Any.Object, boolean>
---@alias Tools.Pretty.Any.Mentioned table<string, Tools.Pretty.Any.Object>

local Pretty; Pretty = { --TODO this could be an Adapt grammar
	---@param Contents string
	---@param Buffer Moonrise.Stream.Formatter.Indented
	String = function(Contents, Buffer)
		Buffer:Write(([["%s"]]):format(Contents))
	end;
	
	---@param Source table
	---@param Buffer Moonrise.Stream.Formatter.Indented
	---@param Flags Tools.Pretty.Any.Flags
	---@param Cache Tools.Pretty.Any.Cache
	---@param Mentioned Tools.Pretty.Any.Mentioned
	Table = function(Source, Buffer, Flags, Cache, Mentioned)
		if not Flags.SkipRootBookends then
			Buffer:Write"{"
		end
		if Flags.Multiline then
			Buffer:NewLine()
		end
		local RestoreIndentLevel
		if OOP.Reflection.Type.Of(Formatter, Buffer) then
			---@cast Buffer Moonrise.Stream.Formatter.Indented
			RestoreIndentLevel = Buffer.IndentLevel
			Buffer.IndentLevel = Buffer.IndentLevel + 1
		end
		local PastFirst = false
		for Key, Value in pairs(Source) do
			if not (Flags.SkipNumericKeys and type(Key) == "number") then
				Buffer:Write"["
				Pretty.Any(
					Key, Buffer, {
						SkipRootBookends = false;
						SkipNumericKeys = false;
						SkipCache = Flags.SkipCache;
						Colorized = Flags.Colorized;
						Multiline = Flags.Multiline;
						ObjectMode = Flags.ObjectMode;
						Override = Flags.Override;
					}, 
					Cache, Mentioned
				)
				Buffer:Write"] = "
			end
			Pretty.Any(
				Value, Buffer, {
					SkipRootBookends = false;
					SkipNumericKeys = false;
					SkipCache = Flags.SkipCache;
					Colorized = Flags.Colorized;
					Multiline = Flags.Multiline;
					ObjectMode = Flags.ObjectMode;
					Override = Flags.Override;
				}, 
				Cache, Mentioned
			)
			--if PastFirst then
				Buffer:Write","
			--else
			--	PastFirst = true
			--end
			if Flags.Multiline then
				Buffer:NewLine()
			end
		end
		if RestoreIndentLevel ~= nil then
			---@cast Buffer Moonrise.Stream.Formatter.Indented
			Buffer.IndentLevel = RestoreIndentLevel
		end
		if not Flags.SkipRootBookends then
			Buffer:Write"}"
		end
	end;

	---@param Value any
	---@param Buffer Moonrise.Stream.Formatter.Indented
	---@param Flags Tools.Pretty.Any.Flags?
	---@param Cache Tools.Pretty.Any.Cache?
	---@param Mentioned Tools.Pretty.Any.Mentioned?
	Any = function(Value, Buffer, Flags, Cache, Mentioned)
		Flags = Flags or {
			Multiline = true;
			SkipRootBookends = false;
			SkipNumericKeys = false;
			SkipCache = false;
			Colorized = true;
			ObjectMode = "Print";
			Override = {};
		}
		if type(Flags.Override) == "table" then
			Flags = Flags.Override[Value] or Flags
		elseif type(Flags.Override) == "function" then
			Flags = Flags.Override(Value) or Flags
		end
		
		Cache = Cache or {}
		Mentioned = Mentioned or {}
		local Type = type(Value)
		local Definition = getmetatable(Value)
		local ShouldCache = (not Flags.SkipCache) and ((Type == "table") or (Type == "userdata"))
		if ShouldCache and (Cache[Value] or Flags.ObjectMode == "Mention") then
			Mentioned[OOP.Reflection.ID.Of(Value, Flags.Colorized)] = Value
			if Definition and rawget(Definition, "__toid") then
				Buffer:Write(rawget(Definition, "__toid")(Value))
			else
				Buffer:Write(tostring(Value))
			end
		else
			if ShouldCache then
				Cache[Value] = true
			end
			if Definition and rawget(Definition, "__pretty") then
				rawget(Definition, "__pretty")(Value, Buffer, Flags, Cache, Mentioned)
			elseif Definition and rawget(Definition, "__tostring") then
				Buffer:Write(
					rawget(Definition, "__tostring")(Value, Flags.Colorized)
				)
			elseif Definition and rawget(Definition, "__toid") then
				Buffer:Write(
					rawget(Definition, "__toid")(Value, Flags.Colorized)
				)
			elseif Type == "table" then
				Pretty.Table(Value, Buffer, Flags, Cache, Mentioned)
			elseif Type == "userdata" then
				Buffer:Write(tostring(Value))
			elseif Type == "string" then 
				Pretty.String(Value, Buffer) 
			else 
				Buffer:Write(tostring(Value))
			end
			if ShouldCache then
				Cache[Value] = nil
			end
		end
	end;
	
	---@param Value any
	---@param Flags Tools.Pretty.Any.Flags?
	---@param IndentString string?
	---@param Cache Tools.Pretty.Any.Cache?
	---@param Mentioned Tools.Pretty.Any.Mentioned?
	---@return string
	ToString = function(Value, Flags, IndentString, Cache, Mentioned)
		local SinkBuffer = Stream.String""
		local Buffer = Formatter(SinkBuffer, IndentString or "  ")
		Pretty.Any(Value, Buffer, Flags, Cache, Mentioned)
		return SinkBuffer.Contents
	end;
	
	---@param Value any
	---@param Flags Tools.Pretty.Any.Flags?
	---@param IndentString string?
	---@param Cache Tools.Pretty.Any.Cache?
	---@param Mentioned Tools.Pretty.Any.Mentioned?
	Print = function(Value, Flags, IndentString, Cache, Mentioned)
		print(Pretty.ToString(Value, Flags, IndentString, Cache, Mentioned))
	end;
}; return Pretty
