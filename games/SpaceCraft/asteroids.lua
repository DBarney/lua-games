local Items = require("items")
local Asteroids = {
	asteroids = {}
}

local asteroidTypes = {
	{
		name = "rocky",
		color = {255,0,0},
	},
	{
		name = "frozen",
		color = {0,0,255},
	},
	{
		name = "metallic",
		color = {255,255,255},
	},
}

function Asteroids:update(dt, dx, dy)
	for i, asteroid in pairs(self.asteroids) do
		asteroid.x = asteroid.x + dx + asteroid.dx * dt
		asteroid.y = asteroid.y + dy + asteroid.dy * dt
		if asteroid.cargo[asteroid.type.name] == 0 then
			self.asteroids[i] = nil
		end
	end
end

function Asteroids:newAsteroid()
	id = math.floor(love.math.random() * 3 + 1)
	x = (love.math.random() - 0.5) * love.graphics.getWidth() * 10
	y = (love.math.random() - 0.5) * love.graphics.getHeight() * 10
	local type = asteroidTypes[id]
	local asteroid = {
		type = type,
		cargo = {},
		x = x,
		y = y,
		dx = (love.math.random() - 0.5),
		dy = (love.math.random() - 0.5)
	}
	asteroid.cargo[type.name] = love.math.random() * 2000
	self.asteroids[#self.asteroids + 1] = asteroid
end

function Asteroids:nearest(x, y)
	x = x or 0
	y = y or 0
	local found
	local distance
	for _, asteroid in pairs(self.asteroids) do
		local dx = asteroid.x - x
		local dy = asteroid.y - y
		local check = math.sqrt(dx*dx + dy*dy)
		if check < (distance or check + 1) then
			distance = check
			found = asteroid
		end
	end
	return found
end

function Asteroids:draw(debug, alpha)
	for i, asteroid in pairs(self.asteroids) do
		love.graphics.setColor(asteroid.type.color)
		local diameter = asteroid.cargo[asteroid.type.name] / 60
		local sides = math.max(diameter / 3,5)
		love.graphics.circle('line', asteroid.x, asteroid.y, diameter, sides)
		if debug then
			love.graphics.print("x:".. string.format("%.1f", asteroid.x).. " y:".. string.format("%.1f", asteroid.y), asteroid.x, asteroid.y)
			love.graphics.print("weight:" .. asteroid.cargo[asteroid.type.name], asteroid.x, asteroid.y + 10)
		end
	end
end
return Asteroids
