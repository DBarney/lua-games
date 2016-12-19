local backgrounds = {}
local tiles = {}
local sprites = {}
local effects = {}

local tileHeight = 32

local map = {
	"____________________",
	"_                  _",
	"_     __           _",
	"_        __        _",
	"_            __    _",
	"_                  _",
	"____________________"
}

local player = {}

local colors = {}
colors[string.byte("_")] = {100,100,100}
colors[string.byte(" ")] = {255,255,255}

function love.load()
	player.x = 2
	player.y = 4
	player.speed = 3
	player.velocity = -6
	player.y_velocity = 0
	player.gravity = -10
end

function love.update(dt)
	local old_x = player.x
	if love.keyboard.isDown('left') then
		player.x = player.x - (player.speed * dt)
	end
	if love.keyboard.isDown('right') then
		player.x = player.x + (player.speed * dt)
	end

	if map[math.floor(player.y)]:byte(math.floor(player.x)) == string.byte("_") or map[math.floor(player.y)]:byte(math.floor(player.x)+1) == string.byte("_") then
		player.x = old_x
	end


	if love.keyboard.isDown('space') then
		if map[math.floor(player.y)+1]:byte(math.floor(player.x)) == string.byte("_") or map[math.floor(player.y)+1]:byte(math.ceil(player.x)) == string.byte("_") then
			print('jump')
			player.y_velocity = player.velocity
		end
	end

	local old_y = player.y
	player.y = player.y + (player.y_velocity * dt)
	if map[math.floor(player.y)]:byte(math.floor(player.x)) == string.byte("_") then
		if player.y_velocity < 0 then
			player.y = math.floor(player.y) + 1
			player.y_velocity = 0
		end
	end
	if map[math.floor(player.y)+1]:byte(math.floor(player.x)) == string.byte("_") or map[math.floor(player.y)+1]:byte(math.ceil(player.x)) == string.byte("_") then
		player.y = math.floor(player.y)
		player.y_velocity = 0
	else
		player.y_velocity = player.y_velocity - player.gravity * dt
	end
end

function love.draw()

	local rows = #map
	local columns = #map[1]

	for row=1, rows do
		for column=1, columns do
			local tile = map[row]:byte(column)
			local color = colors[tile]
			love.graphics.setColor(color[1], color[2], color[3])
			love.graphics.rectangle('fill', column * tileHeight, row * tileHeight, tileHeight, tileHeight)
		end
	end

	love.graphics.setColor(255, 0, 255)
	love.graphics.rectangle('fill', player.x * tileHeight, player.y * tileHeight, tileHeight, tileHeight)

	love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
end
