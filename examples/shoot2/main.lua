local debug = true

local player = {x = 10, y = love.graphics.getHeight() - 42, hit = 0, miss = 0}
local enemy = {x = 30, y = 10, health = 100, direction = 100}

local bullets = {}
local win = false

function love.load()
end

function love.update(dt)
	if win then
		return
	end
	if love.keyboard.isDown('left') then
		player.x = math.max(player.x - dt * 200, 10)
	elseif love.keyboard.isDown('right') then
		player.x = math.min(player.x + dt * 200, love.graphics.getWidth()-42)
	end

	enemy.x = enemy.x + dt * enemy.direction
	if enemy.x > love.graphics.getWidth()-42 then
		enemy.x = love.graphics.getWidth()-42
		enemy.direction = -100
	elseif enemy.x < 10 then
		enemy.x = 10
		enemy.direction = 100
	end


	for i, bullet in pairs(bullets) do
		bullet.y = bullet.y - dt * 400
		if bullet.y < 42 then
			bullets[i] = nil
			if math.abs(bullet.x - (enemy.x + 16)) < 16 then
				player.hit = player.hit + 1
				enemy.health = enemy.health - 10
				if enemy.health < 1 then
					win = true
				end
			else
				player.miss = player.miss + 1
			end
		end
	end
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end

	if key == 'space' and not win then
		bullets[#bullets + 1] = {
			x = player.x + 16,
			y = player.y
		}
	end
end

function love.draw()

	love.graphics.setColor(255,0,255)
	love.graphics.rectangle('fill', player.x, player.y, 32, 32)
	love.graphics.setColor(255, 255 * enemy.health/100, 255 * enemy.health/100)
	love.graphics.rectangle('fill', enemy.x, enemy.y, 32, 32)
	for _, bullet in pairs(bullets) do
		love.graphics.setColor(255,0,0)
		love.graphics.rectangle('fill', bullet.x, bullet.y, 2, 5)
	end
	love.graphics.setColor(255,255,255)
	local total = player.hit + player.miss
	if total > 0 then
		local percent = player.hit / total
		love.graphics.print("Accuracy: " .. percent, 80, 20)
	end
	if win then
		love.graphics.print("you have beat the game!", 100,100)
	end
	if debug then
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
end
