local Animation = {}
local Animation_mt = { __index = Animation}

function Animation.create(...)
	local obj = {
		time = 0,
		idx = 0
	}
	local first = ...
	if type(first) == "number" then
		obj.tweens = {select(2, ...)}
		obj.timeLimit = first
	else
		obj.tweens = {...}
	end
	setmetatable(obj, Animation_mt)
	obj:next()
	return obj
end

function Animation:next()
	if self.idx == #self.tweens then
		self.idx = 0
	end
	self.idx = self.idx + 1
	if self.timeLimit == nil then
		self.time = 0
	end
	self.tweens[self.idx]:reset()
end

function Animation:reset()
	self.idx = 1
	self.time = 0
end

function Animation:update(dt)
	local change
	self.time = self.time + dt
	if self.timeLimit ~= nil then
		if self.time > self.timeLimit then
			return true
		end
		change = dt
	else
		change = self.time
	end
	local current = self.tweens[self.idx]
	if current:update(change) then
		self:next()
	end
	return false
end

return Animation
