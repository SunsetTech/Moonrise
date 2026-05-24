local Stream = require"Moonrise.Stream"
local Test = require"Moonrise.Test"

local function MakeTests(Class)
	return Test.Series(
		Class.__type, {
			Test.Passes(
				"Initialize", function()
					local TestString = "Hello World!"
					local TestStream = Class(TestString)
					TestStream:Goto(1)
					local Contents = TestStream:Read(TestStream:Size())
					return Contents == TestString
				end
			);
			Test.Passes(
				"Successive writes", function()
					local A = "Hello"
					local B = " "
					local C = "World!"
					local TargetString = A .. B .. C
					local TestStream = Class""
					TestStream:Write(A)
					TestStream:Write(B)
					TestStream:Write(C)
					TestStream:Goto(1)
					local Contents = TestStream:Read(TestStream:Size())
					return Contents == TargetString
				end
			);
			Test.Passes(
				"Successive reads", function()
					local TestString = "Hello World!"
					local TestStream = Class(TestString)
					local Content = ""
					repeat
						Content = Content .. TestStream:Read(1)
					until TestStream:At() > TestStream:Size()
					return Content == TestString
				end
			);
			Test.Passes(
				"Read past end", function()
					local TestString = "a"
					local TestStream = Class(TestString)
					TestStream:Goto(2)
					local Content = TestStream:Read(1)
					return Content == ""
				end
			)
		}
	)
end

return Test.Series(
	"Moonrise.Stream", {
		MakeTests(Stream.String);
		MakeTests(Stream.Buffer);
	}
)
