local TF = require"Moonrise.Adapt.Transform"
local String = require"Moonrise.Grammar.String"
local BuiltinLenses = require"Moonrise.Grammar.Lenses"

---@type table<string, Adapt.Transform.Lens.Definition>
local Lenses = {
	Setting = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			return Success, Success and {Key = Result[1]; Value = Result[2][1]}
		end;
		Lower = function()
			error"Not implemented";
		end;
	};
}

return TF.Grammar{
	Value = String.Create(TF.Bytes(1)^1);
	Key = (TF.Bytes(1) - TF.String"=")^1;
	ShortSwitches = TF.String"-" * TF.Rule"Key" / BuiltinLenses.Sequence(2);
	LongSwitch = TF.String"--" * String.Create(TF.Rule"Key") / BuiltinLenses.Sequence(2);
	Option = (TF.Rule"LongSwitch" + TF.Rule"ShortSwitches") / BuiltinLenses.Select;
	(
		  TF.Rule"Option" 
		* (
			(TF.String"=" * TF.Rule"Value") / BuiltinLenses.Sequence(2)
		)^-1
	) / Lenses.Setting;
}
