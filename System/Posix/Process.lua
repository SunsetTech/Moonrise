local posix = require("posix")

local Process; Process = {
	Fork = function(Child, Parent)
		local PID = posix.fork()
		if (PID == 0) then
			return Child(PID)
		else
			return Parent(PID)
		end
	end;
	
	Pipe = function()
		local Read, Write = posix.pipe()
		return {
			Read = Read;
			Write = Write;
		}
	end;
	
	Open = function(Program, Arguments)
		Child = {
			In = Process.Pipe();
			Out = Process.Pipe();
			Error = Process.Pipe();
		}
		
		return Process.Fork(
			function(PID)
				posix.close(Child.In.Write)
				posix.dup2(
					Child.In.Read,
					posix.fileno(io.stdin)
				)
				
				posix.close(Child.Out.Read)
				posix.dup2(
					Child.Out.Write,
					posix.fileno(io.stdout)
				)
				
				posix.close(Child.Error.Read)
				posix.dup2(
					Child.Error.Write,
					posix.fileno(io.stderr)
				)
				
				posix.execx(
					{Program,
						unpack(Arguments or {})
					}
				)
			end,
			function(PID)
				posix.close(Child.In.Read)
				posix.close(Child.Out.Write)
				posix.close(Child.Error.Write)
				return 
					PID,
					---@diagnostic disable-next-line: undefined-global
					jit and Child.In.Write or posix.fdopen(Child.In.Write), --there's a bug in lposix under luajit where posix.fdopen does not work, hence the check
					---@diagnostic disable-next-line: undefined-global
					jit and Child.Out.Read or posix.fdopen(Child.Out.Read), --present me thinks this is bad design and may change it
					---@diagnostic disable-next-line: undefined-global
					jit and Child.Error.Read or posix.fdopen(Child.Error.Read)
			end
		)
	end
}

return Process
