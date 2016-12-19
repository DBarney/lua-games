function love.load()
end

local debug = true
local offsets = {
	right = {x=32,y=0},
	left = {x=-32,y=0},
	up = {x=0,y=-32},
	down = {x=0,y=32}
}

local objects = {
	[0] = {
		[5] = {
			state = true
		}
	},
	[6] = {
		[3] = {
			state = true
		}
	}
}

local colors = {
	[true] = {255,255,255},
	[false] = {50,50,50}
}

local player = {x = 10, y = 10, direction = "right"}
function love.update(dt)
	local dx, dy = 0,0
	if love.keyboard.isDown('left') then
		dx = dx - dt
	end
	if love.keyboard.isDown('right') then
		dx = dx + dt
	end
	if love.keyboard.isDown('up') then
		dy = dy - dt
	end
	if love.keyboard.isDown('down') then
		dy = dy + dt
	end

	if dx > 0 then
		player.direction = "right"
	elseif dx < 0 then
		player.direction = "left"
	elseif dy > 0 then
		player.direction = "down"
	elseif dy < 0 then
		player.direction = "up"
	end

	player.x = player.x + dx * 60
	player.y = player.y + dy * 60
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
	if key == 'space' then
		print('interacting')
		local direction = offsets[player.direction]
		local x = math.floor((direction.x + player.x+16)/32)
		print(x)
		local column = objects[x]
		if column ~= nil then
			local y = math.floor((direction.y + player.y+16)/32)
			print(y)
			local object = column[y]
			if object ~= nil then
				print(object.state)
				object.state = not object.state
			end
		end
	end
end

function love.draw()
	love.graphics.setColor(255,0,255)
	love.graphics.rectangle('fill', player.x, player.y, 32, 32)
	local direction = offsets[player.direction]
	love.graphics.rectangle('line', math.floor((player.x+16)/32)*32 + direction.x, math.floor((player.y+16)/32)*32 + direction.y, 32, 32)
	love.graphics.setColor(0,255,0)
	love.graphics.line(player.x+16, player.y+16, direction.x/2 + player.x + 16, direction.y/2 + player.y + 16)

	for column, rows in pairs(objects) do
		for row, object in pairs(rows) do
			love.graphics.setColor(unpack(colors[object.state]))
			love.graphics.rectangle('fill', column * 32, row * 32, 32, 32)
		end
	end
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
end
