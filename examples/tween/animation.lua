local Animation = {}
local Animation_mt = { __index = Animation}

function Animation.create(...)
	local obj = {
		tweens = {...},
		time = 0,
		idx = 0
	}
	setmetatable(obj, Animation_mt)
	obj:next()
	return obj
end

function Animation:next()
	if self.idx == #self.tweens then
		self.idx = 0
	end
	self.idx = self.idx + 1
	self.time = 0
	self.tweens[self.idx]:reset()
end

function Animation:update(dt)
	self.time = self.time + dt
	local current = self.tweens[self.idx]
	if current:update(self.time) then
		self:next()
	end
end

return Animation
