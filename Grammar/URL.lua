---@diagnostic disable:trailing-space
local TF = require"Moonrise.Adapt.Transform"

local function NYI()
	error"Not Yet Coded"
end

local StringParser; StringParser = {
	Raise = function(Recurse, Argument)
		local Success, Result = Recurse(Argument)
		return Success, Success and table.concat(Result)
	end;
	Lower = NYI;
	Create = function(Pattern)
		return Pattern / StringParser 
	end
}

---@type table<string,table<Adapt.MethodName, Adapt.Transform.Lens.Method>>
local Lenses = {
	Protocol = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			return Success, Success and Result[1]
		end;
		Lower = NYI;
	};
	Domain = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			local Parts = {Result[1]}
			for _, Part in pairs(Result[2]) do
				table.insert(Parts, Part[2])
			end
			return Success, Parts
		end;
		Lower = NYI;
	};
	Port = {
		Raise = function(Recurse, Argument)
			local Success, Result = Recurse(Argument)
			return Success, Result
		end;
		Lower = NYI;
	};
	Path = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			local Parts = {}
			for _, Part in pairs(Result) do
				table.insert(Parts, Part[2])
			end
			return Success, Parts

		end;
		Lower = NYI;
	};
	Parameter = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			return Success, Success and {Key = Result[1]; Value=Result[3]}
		end;
		Lower = NYI;
	};
	Parameters = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			local Parts={Result[2]}
			for Index = 3, #Result do
				if Result[Index][1] then
					table.insert(Parts, Result[Index][1][2])
				end
			end
			return Success, Success and Parts
		
		end;
		Lower = NYI;
	};
	URL = {
		Raise = function (Recurse, Argument)
			local Success, Result = Recurse(Argument)
			return Success, Success and {
				Protocol = Result[1][1];
				Domain = Result[2];
				Port = (Result[3][1] and Result[3][1][2] or "");
				Path = Result[4][1];
				Parameters = Result[5][1];
			}
		end;
		Lower = NYI;
	};
}

return TF.Grammar{
	Protocol = (
		StringParser.Create(
			(
				TF.Bytes(1) 
				- TF.String"://"
			) ^ 0
		)
		* TF.String"://"
	) / Lenses.Protocol;
	
	Domain = TF.Grammar{
		Segment = StringParser.Create(
			TF.All(
				TF.Dematch(
					TF.Bytes(1), 
					TF.Set"./:"
				)
			)
		);
		
		TF.Lens(
			TF.Sequence{
				TF.Rule"Segment",
				TF.Atleast(
					1, TF.Sequence{
						TF.String".",
						TF.Rule"Segment"
					}
				)
			},
			Lenses.Domain.Raise,
			Lenses.Domain.Lower
		)
	};

	Port = TF.String":" * StringParser.Create(TF.Range("0","9")^1); --TF.Sequence{TF.String":", StringParser.Create(TF.Atleast(1, TF.Range("0","9")))};

	Path = TF.Grammar{
		Segment = StringParser.Create(TF.All(TF.Dematch(TF.Bytes(1), TF.Set"/?")));
		TF.Lens(
			TF.Atleast(
				1, TF.Sequence{
					TF.Atleast(1, TF.String"/"), 
					TF.Rule"Segment"
				}
			),
			Lenses.Path.Raise,
			Lenses.Path.Lower
		);
	};
	
	Parameters = TF.Grammar{
		Segment = TF.Grammar{
			Key = StringParser.Create(
				(TF.Bytes(1) - TF.String"=")^1
			);
			Value = StringParser.Create(
				(TF.Bytes(1) - TF.String"&")^1
			);
			(
				TF.Rule"Key"* TF.String"=" * TF.Rule"Value"
			) / Lenses.Parameter
		};
		(
			TF.String"?"
			* TF.Rule"Segment"
			* (
				TF.String"&"
				* TF.Rule"Segment"
			)^0
		) / Lenses.Parameters;
	};
	(
		TF.Rule"Protocol"^-1
		* TF.Rule"Domain"
		* (TF.Rule"Port"^-1)
		* (TF.Rule"Path"^-1)
		* (TF.Rule"Parameters"^-1)
	) / Lenses.URL;
} --TODO this definitely parses things which are not URLs too
