---@diagnostic disable:trailing-space
local Reflection; Reflection = {
	Type = {
		Name = function(Object)
			local Meta = getmetatable(Object)
			return Meta and Meta.__type or type(Object)
		end;
		
		Of = function(Class, Object)
			local Meta = getmetatable(Object)
			if Meta then
				if Meta == Class then
					return true
				elseif Meta.__inherited then
					return Meta.__inherited[Class.__type]
				elseif Meta.__implements then
					local Implements = Meta:__implements(Class)
					return Implements
				end
			end
			return false
		end;
	};
	ID = {
		Of = function(Object, Colorized)
			local Definition = getmetatable(Object)
			if Definition and Definition.__toid then
				return Definition.__toid(Object, Colorized)
			else
				return tostring(Object)
			end
		end;
	};
	Color = {
		Of = function(Object)
			local Definition = getmetatable(Object)
			if Definition and Definition.__getcolor then
				return Definition.__getcolor(Object)
			end
		end;
	}
}; return Reflection
