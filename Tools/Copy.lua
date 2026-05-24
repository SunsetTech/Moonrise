--this is over-engineered and I do not care
--- NOTE: the defaults are set to give typical "deep copy" behavior
---@diagnostic disable:trailing-space
local Copy = {}

---@class Tools.Copy.Table.Definition.Flags
---@field public Mode "Copy" | "Reference" | "Drop"
---@field public Flags Tools.Copy.Table.Flags?
local DefaultDefinitionFlags = {
	Mode = "Reference";
	Flags = nil;
}

---@class Tools.Copy.Table.Flags
---@field public Definition Tools.Copy.Table.Definition.Flags?
---@field public CopyKeys boolean
---@field public CopyValues boolean
---@field public Values Tools.Copy.Value.Flags?
local DefaultTableFlags = {
	Definition = DefaultDefinitionFlags;
	Values = nil;
	CopyKeys = false;
	CopyValues = true;
}

---@generic Type: table
---@param What Type
---@param Flags Tools.Copy.Table.Flags?
---@param Cache table?
---@return Type
function Copy.Table(What, Flags, Cache)
	Flags = Flags or DefaultTableFlags
	Cache = Cache or {}
	if Cache[What] then
		return Cache[What]
	end
	
	local Clone = {}
	Cache[What] = Clone
	for Key, Value in pairs(What) do
		if Flags.CopyKeys then
			Key = Copy.Value(Key, Flags.Values, Cache)
		end
		if Flags.CopyValues then
			Value = Copy.Value(Value, Flags.Values, Cache)
		end
		Clone[Key] = Value
	end
	
	local Definition = getmetatable(What)
	if Definition then
		if rawget(Definition, "__register") then
			Definition:__register(Clone, tostring(Clone))
		end
		
		if Flags.Definition.Mode == "Copy" then
			setmetatable(
				Clone, Copy.Table(
					Definition, 
					Flags.Definition.Flags,
					Cache
				)
			)
		elseif Flags.Definition.Mode == "Reference" then
			setmetatable(Clone, Definition)
		end
	end
	return Clone
end

---@param What function
---@return fun():nil
local function ForUpvalues(What)
	return coroutine.wrap(
		function()
			local Index = 1
			local Name, Value
			repeat
				Name, Value = debug.getupvalue(What, Index)
				if Name then
					coroutine.yield(Index, Name, Value)
				end
				Index = Index + 1
			until Name == nil
		end
	)
end

---@class Tools.Copy.Function.Flags
---@field public Environment table?
---@field public Upvalues "Share" | "Copy" | "Reference"
---@field public Values Tools.Copy.Value.Flags?
local DefaultFunctionFlags = {
	Environment = nil;
	Upvalues = "Reference";
	Values = nil;
}

---@generic Type: function
---@param What Type
---@param Flags Tools.Copy.Function.Flags
---@return Type?
function Copy.Function(What, Flags, Cache)
	Flags = Flags or DefaultFunctionFlags
	Cache = Cache or {}
	if Cache[What] then
		return Cache[What]
	end
	
	local Dump = string.dump(What)
	local Clone = load(Dump,"Copy","b")
	assert(Clone, "Couldn't copy function")
	Cache[What] = Clone
	---@diagnostic disable-next-line:deprecated
	if debug.setfenv and Flags.Environment then
		---@diagnostic disable-next-line:deprecated
		debug.setfenv(Clone, Flags.Environment)
	end
	for Index,Name,Value in ForUpvalues(What) do
		---@diagnostic disable-next-line:deprecated
		if not debug.setfenv and Flags.Environment and Name == "_ENV" then
			debug.setupvalue(Clone,Index,Flags.Environment)
		else
			if Flags.Upvalues == "Share" then
				debug.upvaluejoin(Clone,Index,What,Index)
			elseif Flags.Upvalues == "Reference" then
				debug.setupvalue(Clone,Index,Value)
			elseif Flags.Upvalues == "Copy" then
				debug.setupvalue(
					Clone,
					Index, Copy.Value(
						Value, Flags.Values,
						Cache
					)
				)
			end
		end
	end
	return Clone
end

---@class Tools.Copy.Value.Flags
---@field public CopyFunctions boolean
---@field public Functions Tools.Copy.Function.Flags?
---@field public CopyTables boolean
---@field public Tables Tools.Copy.Table.Flags?
---@field public CopyObjects boolean
---@field public Override table<any, Tools.Copy.Value.Flags> | fun(What: any): Tools.Copy.Value.Flags
---@field public SkipCache boolean
local DefaultValueFlags = {
	CopyTables = true;
	CopyObjects = true;
	CopyFunctions = false;
	SkipCache = false;
	Override = {};
	Functions = nil;
	Tables = nil;
}

---@generic T
---@param What T
---@param Flags Tools.Copy.Value.Flags?
---@param Cache table?
---@return T
function Copy.Value(What, Flags, Cache)
	Flags = Flags or DefaultValueFlags

	if type(Flags.Override) == "function" then
		Flags = Flags.Override(What) or Flags
	else
		Flags = Flags.Override[What] or Flags
	end
	Cache = Cache or {}
	
	local Clone
	if not Flags.SkipCache then
		Clone = Cache[What]
	end
	
	if not Clone then
		local Type = type(What)
		local Definition = getmetatable(What)
		
		if Definition and (Type == "table" or Type == "userdata") then
			if Flags.CopyObjects then
				if rawget(Definition, "__copy") then
					Clone = Definition.__copy(What, Flags, Cache)
				elseif Type == "table" then
					Clone = Copy.Table(What, Flags.Tables, Cache)
				else
					Clone = What
				end
			else 
				Clone = What
			end
		elseif Type == "table" and Flags.CopyTables then
			Clone = Copy.Table(What, Flags.Tables, Cache)
		elseif Type == "function" and Flags.CopyFunctions then
			Clone = Copy.Function(What, Flags.Functions, Cache)
		else
			Clone = What
		end
		
		if not Flags.SkipCache then
			Cache[What] = Clone
		end
	end
	
	return Clone
end

return Copy
