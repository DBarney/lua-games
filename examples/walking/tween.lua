local Tween = {}
local Tween_mt = { __index = Tween}

function Tween.create(time, object, items, f)
	local obj = {
		time = time,
		object = object,
		items = items,
		initial = {},
		f = f or Tween.linear
	}
	setmetatable(obj, Tween_mt)
	obj:reset()
	return obj
end

function Tween:reset()
	for key in pairs(self.items) do
		self.initial[key] = self.object[key]
	end
end

function Tween:update(dt)
	local percent = math.min(dt/self.time, 1)
	self:setValues(self.items, self.object, self.initial, percent)
	return percent == 1
end

function Tween:setValues(items, object, initial, percent)
	-- TODO make this recursive
	for key,final in pairs(items) do
		if type(final) == "string" then
			object[key] = final
		else
			object[key] = self.f(initial[key], final, percent)
		end
	end
end

function Tween.linear(initial, final, percent)
	return initial - (initial - final) * percent
end

return Tween
