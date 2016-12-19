local Container = {}
local Container_mt = { __index = Container}

function Container:new(x, y)
	local obj = {}
	setmetatable(obj, Container_mt)
	return obj
end

function Container:_draw(width, height)
	local x = width - self.x
	local y = height - self.y
	if x < 1 or y < 1 then
		-- skip rendering as nothing will be shown
		return
	end
	love.graphics.translate(self.x, self.y)
	self.draw(x, y)
end

return Container
