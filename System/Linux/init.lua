return {
	EventFD = require"Moonrise.System.Linux.EventFD";
	Spawn = function(Path, Arguments, OnExit)
		local Pipe = require"Moonrise.Heartstrings.Pipe"
		local Process = require"Moonrise.Heartstrings.Process"
		local In, Out, Error = Pipe(), Pipe(), Pipe()
		return Process(
			Path, {
				Arguments = Arguments;
				IO = {
					In = In;
					Out = Out;
					Error = Error;
				};
			}, 
			OnExit
		), In, Out, Error
	end
}
