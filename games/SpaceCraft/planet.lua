local Planet = {
	x = 0,
	y = 0,
	
	landed = false
}

function Planet:update(dx,dy)
	self.x = self.x + dx
	self.y = self.y + dy
end

function Planet:draw(debug, alpha)
	love.graphics.setColor(0,255,0,alpha)
	love.graphics.circle('line', self.x, self.y, 150)
end

return Planet
