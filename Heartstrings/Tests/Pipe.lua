local luv = require"luv"
local Test = require"Moonrise.Test"
local Heartstrings = require"Moonrise.Heartstrings"

return Test.Series(
	"Moonrise.Heartstrings.Pipe", {
		Test.Passes(
			"synchronous cat", function(Output)
				local InputString = "Hello World!"
				local stdin = Heartstrings.Pipe()
				local stdout = Heartstrings.Pipe()
				local stderr = Heartstrings.Pipe()
				local catProcess = Heartstrings.Process(
					"cat", {
						IO = {
							In = stdin;
							Out = stdout;
							Error = stderr;
						}
					}, function (ExitCode, Signal)
						--Output:AddLine"cat exited"
					end
				)
				stdin:Write(InputString)
				local OutputString, Error = stdout:Read(#InputString)
				--Output:AddLine(OutputString or Error or "???")
				stdin:Shutdown()
				stdin:Close()
				stdout:Close()
				stderr:Close()
				catProcess:Close()
				return OutputString == InputString
			end
		);
		Test.Passes(
			"coroutine to coroutine cat pipe 20 writes", function(Output)
				local Controller = Heartstrings.Pool()
				local InputString = "Hello World!"
				local stdin, stdout, stderr = 
					Heartstrings.Pipe(),
					Heartstrings.Pipe(),
					Heartstrings.Pipe()
				local catProcess
				Controller:Wrap(
					function()
						catProcess = Heartstrings.Process(
							"cat", {
								IO = {
									In = stdin;
									Out = stdout;
									Error = stderr;
								};
							}
						)
						--Output:AddLine"cat exited"
						catProcess:Close()
						stderr:Close()
					end
				)
				local SuccessCounter = 0
				Controller:Wrap(
					function()
						for _ = 1,20 do
							local OutputString = stdout:Read(#InputString)
							--Output:AddLine("Read ".. OutputString)
							if OutputString == InputString then
								SuccessCounter = SuccessCounter + 1
							end
						end
						stdout:Close()
					end
				)
				Controller:Wrap(
					function()
						for _ = 1,20 do
							--Output:AddLine("Writing ".. InputString)
							stdin:Write(InputString)
						end
						stdin:Shutdown()
						stdin:Close()
					end
				)
				Controller:Loop(Heartstrings.Pump)
				return SuccessCounter == 20
			end
		)
	}
)
