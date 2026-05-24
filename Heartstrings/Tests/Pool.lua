local luv = require"luv"
local Test = require"Moonrise.Test"
local Heartstrings = require"Moonrise.Heartstrings"

return Test.Series(
	"Moonrise.Heartstrings.Pool", {
		Test.Passes(
			"Simulated Async", function(Output)
				local Controller = Heartstrings.Pool()
				local Counter = 0
				for A = 1, 3 do
					Controller:Wrap(
						function()
							local SubController = Heartstrings.Pool()
							for B = 1, 3 do
								SubController:Wrap(
									function()
										local Timer = Heartstrings.Timer()
										assert(Timer, "Couldn't create Timer")
										for C = 1, 3 do
											Counter = Counter + 1
											--Output:AddLine(tostring(A) ..":".. tostring(B) ..":".. tostring(C) .."=".. tostring(Counter))
											Timer:Sleep(math.random(10,20))
										end
										Timer:Close()
									end
								)
							end
							SubController:Loop()
						end
					)
				end
				Controller:Loop(Heartstrings.Pump)
				return Counter == 3*3*3
			end
		)
	}
)
