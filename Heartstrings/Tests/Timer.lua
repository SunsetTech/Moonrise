local Test = require"Moonrise.Test"
local Heartstrings = require"Moonrise.Heartstrings"

return Test.Series(
	"Moonrise.Heartstrings.Timer", {
		Test.Passes(
			"Blocking :Sleep()", function(Output)
				local Sleeper = Heartstrings.Timer()
				local Start = os.time()
				Sleeper:Sleep(1000)
				local End = os.time()
				return (End-Start) >= 1
			end
		)
	}
)
