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
	x = 0,
	y = 0,
	rotation = 0,
	dx = 0,
	dy = 0,
	currentFuel = 1000,
	maxFuel = 1000,
	currentShield = 5,
	maxShield = 5,
	currentArmor = 2,
	maxArmor = 2,

	shieldFlash = 0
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
		self.currentFuel = self.currentFuel - dt * 10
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

	for i,bullet in pairs(self.bullets) do
		bullet.x = bullet.x + (dt * bullet.dx * bullet.speed)
		bullet.y = bullet.y + (dt * bullet.dy * bullet.speed)
		bullet.distance = bullet.distance + dt * bullet.speed
		if bullet.distance > bullet.maxDistance then
			self.bullets[i] = nil
		end
	end

	self.shieldFlash = math.max(self.shieldFlash - dt, 0)

	return -self.dx, -self.dy
end

function Player:pickup(items)
	-- this needs to be reworked. collection sucks right now
	local item = items:checkHit(self.x, self.y, 30, true)
	if item ~= nil then
		self.items[#self.items + 1] = item
	end
end

function Player:check(dt, ...)
	local objects = {...}
	for i,bullet in pairs(self.bullets) do
		for _,object in pairs(objects) do
			if object:checkHit(bullet.x, bullet.y, 0, true) ~= nil then
				self.bullets[i] = nil
			end
		end
	end

	for _, object in pairs(objects) do
		local obj = object:checkHit(self.x, self.y, 30, true)
		if obj ~= nil then
			local dx = obj.dx * dt - self.dx
			local dy = obj.dy * dt - self.dy
			local damage = math.sqrt(dx * dx + dy * dy)
			self.currentShield = self.currentShield - damage
			if self.currentShield <= 0 then
				self.currentArmor = self.currentArmor - damage
				if self.currentArmor <= 0 then
					self.state = "dead"
					return
				end
			end
			-- mode backwards
			self.x = self.x - self.dx
			self.y = self.y - self.dy
			obj.x = obj.x - obj.dx * dt
			obj.y = obj.y - obj.dy * dt
			-- rework this to take into account angle, and weights
			-- change velocity of both
			obj.dx, self.dx = self.dx, obj.dx * dt
			obj.dy, self.dy = self.dy, obj.dy * dt
			self.shieldFlash = 1

		end
	end
end

function Player:fire()
	local dx = math.sin(-self.rotation)
	local dy = math.cos(-self.rotation)
	self.bullets[#self.bullets + 1] = {
		x = self.x,
		y = self.y,
		dx = dx,
		dy = dy,
		color = self.gun.bulletColor,
		speed = self.gun.bulletSpeed,
		distance = 0,
		maxDistance = self.gun.bulletDistance
	}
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
	for _, bullet in pairs(self.bullets) do
		love.graphics.setColor(unpack(bullet.color))
		love.graphics.line(bullet.x, bullet.y, bullet.x + bullet.dx, bullet.y + bullet.dy)
		if debug then
			love.graphics.print("x:".. string.format("%.1f", bullet.x).. " y:".. string.format("%.1f", bullet.y), bullet.x, bullet.y)
		end
	end
	love.graphics.translate(self.x, self.y)
	love.graphics.rotate(self.rotation)
	love.graphics.setColor(255,0,255)
	love.graphics.polygon('line', -15, -15, 15, -15, 0, 15)
	if self.shieldFlash * 255 > 150 then
		love.graphics.setColor(0,0, self.shieldFlash * 255)
		love.graphics.circle('line', 0, 0, 23)
	end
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
