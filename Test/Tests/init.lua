local Heartstrings = require"Moonrise.Cooperative.Heartstrings"
local Test = require"Moonrise.Test"

local StreamingTests = {}

for Index = 1, 3 do
	table.insert(
		StreamingTests, Test.Passes(
			tostring(Index) .." of 3", function(Output)
				local Sleeper = Heartstrings.Timer()
				Output:AddLine"Sleeping for 1 second"
				Sleeper:Sleep(1000)
				return true
			end
		)
	)
end

return Test.Series(
	"Moonrise.Test", {
		Test.Series("Streaming", StreamingTests)
	}
)
