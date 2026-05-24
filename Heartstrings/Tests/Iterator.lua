local luv = require"luv"
local Test = require"Moonrise.Test"
local Heartstrings = require"Moonrise.Heartstrings"

return Test.Passes(
	"Iterator", function(Output)
		local Controller = Heartstrings.Pool()
		local ReadFD, WriteFD = luv.pipe({nonblock = true}, {nonblock = true})
		local ReadPipe = Heartstrings.Pipe()
		ReadPipe:Open(ReadFD)
		local WritePipe = Heartstrings.Pipe()
		WritePipe:Open(WriteFD)
		Controller:Wrap(
			function()
				for _ = 1, 20 do
					WritePipe:Write("Hello World!\n")
				end
				WritePipe:Write"OK\n"
			end
		)
		Controller:Wrap(
			function()
				local Line
				repeat
					Line = ReadLine(ReadPipe)
					Output:AddLine(Line)
				until Line == "OK"
			end
		)
	end
)
