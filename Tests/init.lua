local Test = require"Moonrise.Test"

return Test.Series(
	"Moonrise", {
		require"Moonrise.Test.Tests";
		require"Moonrise.Stream.Tests";
		require"Moonrise.Cooperative.Heartstrings.Tests";
	}
)
