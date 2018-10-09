local bullets = {}

function love.load()
	love.window.setFullscreen(true, "desktop")
end
function love.mousepressed(x, y, button, istouch)
	local width = love.graphics.getWidth()
	local height = love.graphics.getHeight()
	x = math.max(math.min(x, width - 60), 60)
	y = math.max(math.min(y, height - 60), 60)
	if button == 1 then
		bullets[#bullets + 1] = {
			distance = 0,
			x = x,
			y = height - 40,
			dir = "y"
		}
		bullets[#bullets + 1] = {
			distance = 0,
			y = y,
			x = width - 40,
			dir = "x"
		}
		end
end

function love.update(dt)
	for i,bullet in pairs(bullets) do
		if bullet.dir == "x" then
			bullet.x = bullet.x - dt * 100
			if bullet.x < 0 then
				bullets[i] = nil
			end
		else
			bullet.y = bullet.y - dt * 100
			if bullet.y < 0 then
				bullets[i] = nil
			end
		end
	end
end

function love.draw()
		local x, y = love.mouse.getPosition()

		local width = love.graphics.getWidth()
		local height = love.graphics.getHeight()

		x = math.max(math.min(x, width - 60), 60)
		y = math.max(math.min(y, height - 60), 60)
		love.graphics.setColor(255,255,255,50)
		love.graphics.line(x,0,x,height)
		love.graphics.line(0,y,width,y)
		love.graphics.setColor(255,0,0)
		love.graphics.polygon('line', x - 15, height - 15, x + 15, height - 15, x, height - 45)
		love.graphics.polygon('line', width -15, y - 15, width - 45, y, width - 15, y + 15)
		love.graphics.setColor(0,255,0)
		for _, bullet in pairs(bullets) do
			love.graphics.points(bullet.x, bullet.y)
		end
end
