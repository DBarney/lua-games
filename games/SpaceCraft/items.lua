local Items = {
	items = {}
}

function Items:update(dt, dx, dy)
	for _, item in pairs(self.items) do
		item.x = item.x + item.dx * dt + dx
		item.y = item.y + item.dy * dt + dy
	end
end

function Items:checkHit(x, y, diameter, remove)
	diameter = diameter or 0
	for i, item in pairs(self.items) do
		local dx = item.x - x
		local dy = item.y - y
		if math.sqrt(dx * dx + dy * dy) < 5 + diameter then
			if remove == true then
				self.items[i] = nil
			end
			return item
		end
	end
end

function Items:clear()
	self.items = {}
end

function Items:newItem(x, y)
	self.items[#self.items + 1] = {
		x = x,
		y = y,
		dx = (love.math.random() - 0.5) * 30,
		dy = (love.math.random() - 0.5) * 30
	}
end

function Items:draw(debug, alpha)
	for i, item in pairs(self.items) do
		love.graphics.setColor(0,0,255, alpha)
		love.graphics.circle('line', item.x, item.y, 5)
		if debug then
			love.graphics.print("x:".. string.format("%.1f", item.x).. " y:".. string.format("%.1f", item.y), item.x, item.y)
		end
	end
end
return Items
