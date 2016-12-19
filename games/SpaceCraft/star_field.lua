local StarField = {
	stars = {}
}

function StarField:init(count)
	for i=1, count do
		StarField.stars[i] = {
			x = love.math.random() * (love.graphics.getWidth() - 20),
			y = love.math.random() * (love.graphics.getHeight() - 20)
		}
	end
end

function StarField:update(dx, dy)
	for _, item in pairs(self.stars) do
		item.x = (item.x + dx) % love.graphics.getWidth()
		item.y = (item.y + dy) % love.graphics.getHeight()
	end
end

function StarField:draw(debug)
	for _,star in pairs (self.stars) do
		love.graphics.setColor(255, 255, 255)
		love.graphics.points(star.x - love.graphics.getWidth()/2, star.y - love.graphics.getHeight()/2)
	end
end
return StarField
