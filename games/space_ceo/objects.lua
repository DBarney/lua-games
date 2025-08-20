local Objects = {}

setmetatable(Objext, Objects_mt)

local Objects.class(o)
	local obj = o or obj
	return setmetatable(obj, Objects)
end

local Objects:new()

end

return Objects

Behavior "Orbitor"

function Orbitor:do_gravity(dt)
	-- do gravity calculations
end

Class "Planet" : is Orbital and Positional

local Planet = Class.New() + Orbital + Positional

Planet.do_gravity()

Orbitor:all("do_gravity", dt)
Objects:all("all", "do_gravity", dt)
Objects:all("all", "update", dt)