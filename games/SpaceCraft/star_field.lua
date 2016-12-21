local StarField = {
	stars = {}
}

function StarField:init(count, width, height)
	for i=1, count do
		StarField.stars[i] = {
			x = love.math.random() * width,
			y = love.math.random() * height
		}
	end
end

function StarField:update(dx, dy)
	for _, item in pairs(self.stars) do
		item.x = item.x + dx
		item.y = item.y + dy
	end
end

function StarField:draw(debug, width, height)
	for _,star in pairs (self.stars) do
		love.graphics.setColor(255, 255, 255)
		love.graphics.points((star.x % width), (star.y % height))
	end
end
return StarField
