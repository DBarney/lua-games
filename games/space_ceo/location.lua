local Queues = require("queue")

local Locations = {}

function Locations.new(name, x, y)
	local location = {
		name = name,
		x = x,
		y = y,
		resources = {
			h20 = 1,
			iron = 1,
			carbon = 1,
			silicon = 1,
			oxygen = 1,
			other = 0.1,
		},
		speed = {
			mining = 1
		},
		bonuses = {
			research = 1.5,
			mining = 1
		},
		stockpile = {}
	}
	Queues.push("locations", location)
end

function Locations.update(delta)
	-- produce resources.
	-- when a amount is reached, ship them back to the base
end


function Locations.draw()
	love.graphics.setColor({0, 1, 0})
	Queues.walk("locations", function(location)
		love.graphics.print("[x]", location.x, location.y)
	end)
end
return Locations 