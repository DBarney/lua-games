local Enemies = {
	enemies = {}
}

function Enemies:update(dt, dx, dy)
	for _, enemy in pairs(self.enemies) do
		enemy.x = enemy.x + enemy.dx * dt + dx
		item.y = item.y + item.dy * dt + dy
	end
end

function Enemies:checkHit(x, y)
	for i, enemy in pairs(self.enemies) do
		local dx = enemy.x - x
		local dy = enemy.y - y
		if math.sqrt(dx * dx + dy * dy) < enemy.type.diameter then
			self.enemies[i] = nil
			return enemy
		end
	end
end

function Enemies:clear()
	self.enemies = {}
end

function Enemies:newEnemy(x, y)

end

function Enemies:draw(debug)
	for i, enemy in pairs(self.enemies) do
		enemy:draw()
		if debug then
			love.graphics.print("x:".. string.format("%.1f", enemy.x).. " y:".. string.format("%.1f", enemy.y), asteroid.x, asteroid.y)
		end
	end
end
return Enemies
