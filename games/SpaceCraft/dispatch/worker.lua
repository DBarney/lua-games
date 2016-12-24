local load = require('util.loadFolder')
local worker = {
	actions = load("dispatch/states")
}
local worker_mt = {__index = worker}

function worker.new(x, y)
	local w = {
		max_energy = 1,
		x = x,
		y = y,
		cargo = {},
		energy = 0,
	}
	setmetatable(w, worker_mt)
	return w
end

function worker:assign(info, targets)
	self.state = info.initialState
	self.job = info
	self.targets = targets
	self.target = targets[self.job.initialTarget]
	self.targetInfo = self.job.targets[self.job.initialTarget]
end

function worker:update(dt, dx, dy)
	self.x = self.x + dx
	self.y = self.y + dy
	if self.energy < 0 then
		dt = dt / 2
	end
	local stateName = self.job.stateMapping[self.state]
	self.actions[stateName](self, dt)
	local states = self.job.states[self.state]
	for next, check in pairs(states) do
		passed, target = check(self)
		if passed then
			print(next)
			self.state = next
			if target ~= nil then
				print("changing target", target, self.targets[target])
				self.target = self.targets[target]
				self.targetInfo = self.job.targets[target]
			end
			return
		end
	end
end

function worker:draw(debug, width, height)
	love.graphics.setColor(255, 255, 255)
	love.graphics.circle('line', self.x, self.y, 2)
	if self.state == "mine" then
		love.graphics.setColor(255, 0, 0)
		love.graphics.line(self.x, self.y, self.target.x, self.target.y)
	end
	if debug then
		-- love.graphics.setColor(255, 255, 255)
		-- love.graphics.print("x:".. string.format("%.1f", self.x).. " y:".. string.format("%.1f", self.y), self.x, self.y)
	end
end

return worker
