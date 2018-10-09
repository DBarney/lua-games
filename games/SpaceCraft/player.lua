local Player = {
	rotationSpeed = 3,
	impluse = 2,
	gun = {
		bulletDistance = 150,
		bulletSpeed = 200,
		bulletColor = {255,0,0}
	},
	bullets = {},
	items = {},
	mines = {},
	cargo = {},
	x = 0,
	y = 0,
	rotation = 0,
	dx = 0,
	dy = 0,
	currentFuel = 1,
	maxFuel = 1,
	currentShield = 5,
	maxShield = 5,
	currentArmor = 2,
	maxArmor = 2,

	shieldFlash = 0,
	isMining = false
}

function Player:rotate(rotate)
	self.rotation = self.rotation + rotate * self.rotationSpeed
	if self.rotation < 0 then
		self.rotation = math.pi * 2 - self.rotation
	elseif self.rotation > math.pi * 2 then
		self.rotation = self.rotation - math.pi * 2
	end
end

function Player:update(dt, isAccelerating)
	if self.state == "dead" then
		return 0,0
	end
	if isAccelerating and self.currentFuel > 0 then
		self.currentFuel = self.currentFuel - dt / 100
		self.state = "accelerating"
		self.dx = self.dx + self.impluse * dt * math.sin(-self.rotation)
		self.dy = self.dy + self.impluse * dt * math.cos(-self.rotation)
	else
		self.state = "idle"
	end
	if self.currentShield < self.maxShield and self.currentFuel > 0 and self.shieldFlash < 0.25 then
		self.currentFuel = self.currentFuel - dt * 15
		self.currentShield = self.currentShield + dt
	end

	self.shieldFlash = math.max(self.shieldFlash - dt, 0)

	return -self.dx, -self.dy
end

function Player:mine(dt, Asteroids)
	self.mines = {}
	for i, asteroid in pairs(Asteroids.asteroids) do
		if math.abs(asteroid.x) < 100 and math.abs(asteroid.y) < 100 then
			self.mines[#self.mines + 1] = asteroid
			self.cargo[asteroid.type.name] = (self.cargo[asteroid.type.name] or 0) + dt
			asteroid.cargo[asteroid.type.name] = asteroid.cargo[asteroid.type.name] - dt
			if asteroid.cargo[asteroid.type.name] < 0 then
				Asteroids.asteroids[i] = nil
			end
		end
	end
end

function Player:shield()
	return math.max(self.currentShield, 0) / self.maxShield
end

function Player:fuel()
	return math.max(self.currentFuel, 0) / self.maxFuel
end

function Player:armor()
	return math.max(self.currentArmor, 0) / self.maxArmor
end

function Player:draw(debug, width, height)
	if self.state == "dead" then
		love.graphics.setColor(255,0,0)
		love.graphics.print("You died.", self.x, self.y)
		return
	end
	love.graphics.push()
	love.graphics.rotate(self.rotation)
	love.graphics.setColor(255,0,0)
	-- draw mining lines
	local jitter = {}
	for i=1, 10 do
		jitter[#jitter + 1] = love.math.random()*10 - 5
		jitter[#jitter + 1] = 10 * i + love.math.random()*10
	end
	for _,mine in pairs(self.mines) do
		love.graphics.push()
		love.graphics.rotate(math.atan2(mine.y, mine.x) - self.rotation - math.pi/2)
		love.graphics.line(self.x, self.y, unpack(jitter))
		love.graphics.pop()
	end
	self.mines = {}

	love.graphics.setColor(255,0,255)
	love.graphics.polygon('line', -15, -15, 15, -15, 0, 15)

	if self.state == "accelerating" then
		love.graphics.setColor(255,0,0)
		love.graphics.polygon('line', -4, -15, 4, -15, 6 * love.math.random() -3, -27 + 3 * love.math.random())
	end
	love.graphics.pop()
end

function Player:debug(info)
	info.rotation = self.rotation
	info.itemCount = #self.items
	info.shields = self.shieldFlash
end


return Player
