local Test = require"Moonrise.Test"

return Test.Series(
	"Moonrise.Cooperative.Heartstrings", {
		require"Moonrise.Cooperative.Heartstrings.Tests.Pipe";
		require"Moonrise.Cooperative.Heartstrings.Tests.Pool";
		require"Moonrise.Cooperative.Heartstrings.Tests.Timer";
	}
)
