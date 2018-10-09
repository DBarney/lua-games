
local Colors = {
	colors = {
		["#"] = {100,100,100},
		[" "] = {255,255,255},
		["b"] = {100,0,100},
		["d"] = {100,100,0}
	}
}

function Colors:draw(tile, x ,y, height, width)
	local color = self.colors[tile]
	love.graphics.setColor(color[1], color[2], color[3])
	love.graphics.rectangle('fill', x, y, height, width)
end

return {Colors = Colors}
