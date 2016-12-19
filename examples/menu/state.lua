local State = {}
local State_mt = { __index = State }

function State.create()
	local obj = {
		binding = {},
		objects = {}
	}
	setmetatable(obj, State_mt)
	return obj
end

function State:update(dt)
end

function State:keypressed(key)
	local next = self.binding[key]
	if next ~= nil then
		return next
	end
end

function State:draw()
	for _, object in pairs(self.objects) do
		object.draw()
	end
end

function State:bind(next, key)
	self.binding[key] = next
end

return State
