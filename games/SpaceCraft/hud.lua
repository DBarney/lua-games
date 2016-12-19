local HUD = {}

function HUD:draw(width, height, player, map)
	love.graphics.setColor(0,0,0)
	love.graphics.rectangle('fill', 0, 0, width / 6, height)
	love.graphics.setColor(255, 255, 255)
	love.graphics.line(width / 6, 0, width / 6, height)
	map:draw(width, height)

end

return HUD
