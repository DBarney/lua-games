local Improvements = require('content.improvements')
local Resources = require('content.resources')
local Robots = require('content.robots')
local Base = {
	x = 0,
	y = 0,
	cargo = {
		Cu = 40,
		Si = 40,
		F = 40,
		C = 40
	},
	production = {},
	storage = {},
	current = {},
	improvements = {
		["solar panel"] = 2,
		["storage tank"] = 1,
		["battery bank"] = 1,
		["fuel tank"] = 1,
		["warmer"] = 1,
		["smelter"] = 1,
		["forge"] = 1
	}
}

function Base:energy()
	return self.current.energy/self.storage.energy
end

function Base:reCalculateUsage()
	for name, count in pairs(self.improvements) do
		local item = Improvements[name]
		if item == nil then
			error("'" ..name .. "' is missing")
		end
		local production = item.production or {}
		for name, value in pairs(production) do
			self.production[name] = (self.production[name] or 0) + value
		end

		local storage = item.storage or {}
		for name, value in pairs(storage) do
			self.storage[name] = (self.storage[name] or 0) + value
		end

	end
end

function Base:build(name)
	local item = Improvements[name]
	if item ~= nil then
		for id, needed in pairs(item.requirements) do
			if (self.cargo[id] or 0) < needed then
				return
			end
		end
		for id, needed in pairs(item.requirements) do
			self.cargo[id] = self.cargo[id] - needed
		end
		self.improvements[name] = (self.improvements[name] or 0) + 1
		self:reCalculateUsage()
		return
	end
	local item = Robots[name]
	if item ~= nil then
		for id, needed in pairs(item.requirements) do
			if (self.cargo[id] or 0) < needed then
				return
			end
		end
		for id, needed in pairs(item.requirements) do
			self.cargo[id] = self.cargo[id] - needed
		end
		Dispatch:newWorker()
	end
end

function Base:updateProduction(dt)
	for name, value in pairs(self.production) do
		self.current[name] = (self.current[name] or 0) + value * dt
	end
end

function Base:capCurrent()
	for name, value in pairs(self.current) do
		self.current[name] = math.min(self.current[name], self.storage[name])
	end
end

function Base:updateImprovements(dt)
	for name, count in pairs(self.improvements) do
		local improvement = Improvements[name]
		for _,item in pairs(improvement.refines or {}) do
			local ratio = Resources[item]
			if ratio ~= nil and (self.cargo[item] or 0) > 0 then
					local amount = math.min(math.min(dt * count, self.current.energy), self.cargo[item])
					if amount == 0 then
						return
					end
					self.current.energy = self.current.energy - amount
					self.cargo[item] = self.cargo[item] - amount
					for name, value in pairs(ratio) do
						self.cargo[name] = (self.cargo[name] or 0) + amount * value
					end
			end
		end
	end
end

function Base:dropCargo()
	for name,value in pairs(self.cargo) do
		if value == 0 then
			self.cargo[name] = nil
		end
	end
end

function Base:update(dt, dx, dy)
	self.x = self.x + dx
	self.y = self.y + dy
	self:updateProduction(dt)
	self:updateImprovements(dt)
	self:capCurrent()
	self:dropCargo()
end

function Base:draw(debug, alpha)
	love.graphics.setColor(0,255,0,alpha)
	love.graphics.circle('line', self.x, self.y, 150)
	if debug then
		local count = 0
		for key, value in pairs(self.cargo) do
			love.graphics.print(key .. ": " .. value, self.x, self.y + count*20)
			count = count + 1
		end
	end
end

return Base
