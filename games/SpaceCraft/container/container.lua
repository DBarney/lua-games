local Container = {}
local Container_mt = { __index = Container}

function Container.new(x, y, obj)
	local obj = obj or {}
	obj.x = x
	obj.y = y
	setmetatable(obj, Container_mt)
	return obj
end

function Container:draw(width, height, debug, info)
	if width < 1 or height < 1 then
		-- skip rendering as nothing will be shown
		return
	end
	love.graphics.push()
	love.graphics.translate(self.x, self.y)
	self:_draw(width, height, debug, info)
	love.graphics.pop()
end

return Container
