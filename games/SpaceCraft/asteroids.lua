local Items = require("items")
local Asteroids = {
	asteroids = {}
}

local asteroidTypes = {
	{
		next = 0,
		sides = 7,
		diameter = 7,
		health = 4,
		childrenCount = 0,
		itemRate = 0.2
	},
	{
		next = 1,
		sides = 13,
		diameter = 17,
		health = 5,
		childrenCount = 3,
		itemRate = 0.3
	},
	{
		next = 2,
		sides = 13,
		diameter = 27,
		health = 9,
		childrenCount = 2,
		itemRate = 0.4
	}
}

function Asteroids:update(dt, dx, dy)
	for _, asteroid in pairs(self.asteroids) do
		asteroid.x = asteroid.x + asteroid.dx * dt + dx
		asteroid.y = asteroid.y + asteroid.dy * dt + dy
		asteroid.hitTimer = asteroid.hitTimer - dt
	end
end

function Asteroids:checkHit(x, y, diameter, remove)
	diameter = diamerer or 0
	for j, asteroid in pairs(self.asteroids) do
		local dx = asteroid.x - x
		local dy = asteroid.y - y
		if math.sqrt(dx * dx + dy * dy) < asteroid.type.diameter then
			asteroid.hitTimer = .5
			if remove == true then
				asteroid.hitCount = asteroid.hitCount + 1
				if asteroid.hitCount == asteroid.type.health then
					if love.math.random() > asteroid.type.itemRate then
						Items:newItem(asteroid.x, asteroid.y)
					end
					self.asteroids[j] = nil
					for i=0,asteroid.type.childrenCount do
						self:newAsteroid(asteroid.x, asteroid.y, asteroid.type.next)
					end
				end
			end
			return asteroid
		end
	end
end

function Asteroids:newAsteroid(x, y, id)
	if id == 0 then
		return
	end
	id = id or math.floor(love.math.random() * 3 + 1)
	x = x or 10 + love.math.random() * (love.graphics.getWidth() - 20) - love.graphics.getWidth()/2
	y = y or 10 + love.math.random() * (love.graphics.getHeight() - 20) - love.graphics.getHeight()/2
	local type = asteroidTypes[id]
	self.asteroids[#self.asteroids + 1] = {
		color = {255,255,255},
		type = type,
		x = x,
		y = y,
		dx = (love.math.random() - 0.5) * 30,
		dy = (love.math.random() - 0.5) * 30,
		hitCount = 0,
		hitTimer = 0
	}
end

function Asteroids:draw(debug, alpha)
	for i, asteroid in pairs(self.asteroids) do
		local r, g, b = unpack(asteroid.color)
		love.graphics.setColor(r, g - asteroid.hitTimer * 200, b - asteroid.hitTimer * 200, alpha)
		love.graphics.circle('line', asteroid.x, asteroid.y, asteroid.type.diameter, asteroid.type.sides)
		if debug then
			love.graphics.print("x:".. string.format("%.1f", asteroid.x).. " y:".. string.format("%.1f", asteroid.y), asteroid.x, asteroid.y)
		end
	end
end
return Asteroids
