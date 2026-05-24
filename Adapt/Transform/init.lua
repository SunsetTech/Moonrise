---@diagnostic disable:trailing-space
return {
	All = require"Moonrise.Adapt.Transform.All";
	Atleast = require"Moonrise.Adapt.Transform.Atleast";
	Atmost = require"Moonrise.Adapt.Transform.Atmost";
	Base = require"Moonrise.Adapt.Transform.Base";
	Bytes = require"Moonrise.Adapt.Transform.Bytes";
	Compound = require"Moonrise.Adapt.Transform.Compound";
	Dynamic = require"Moonrise.Adapt.Transform.Dynamic";
	Grammar = require"Moonrise.Adapt.Transform.Grammar";
	Lens = require"Moonrise.Adapt.Transform.Lens";
	Lookahead = require"Moonrise.Adapt.Transform.Lookahead";
	Jump = require"Moonrise.Adapt.Transform.Jump";
	Packed = require"Moonrise.Adapt.Transform.Packed";
	Print = require"Moonrise.Adapt.Transform.Print";
	Range = require"Moonrise.Adapt.Transform.Range";
	String = require"Moonrise.Adapt.Transform.String";
	Select = require"Moonrise.Adapt.Transform.Select";
	Sequence = require"Moonrise.Adapt.Transform.Sequence";
	Set = require"Moonrise.Adapt.Transform.Set";
	Success = require"Moonrise.Adapt.Transform.Success";
	Value = require"Moonrise.Adapt.Transform.Value";
	Without = require"Moonrise.Adapt.Transform.Without";
	
	---@deprecated
	Expect = require"Moonrise.Adapt.Transform.Expect";
	---@deprecated
	Dematch = require"Moonrise.Adapt.Transform.Without";
	---@deprecated
	Rule = require"Moonrise.Adapt.Transform.Jump";
	---@deprecated
	DebugBuoy = require"Moonrise.Adapt.Transform.Print";
}
