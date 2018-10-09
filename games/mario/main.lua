local player = {
	velocity = {x=0,y=0}
}
local maps = {}
local selected = 1

local info = {
	tiles = {},
	defines = {}
}
local responder

local debug = {
	points = {}
}
local gravity = -0.5
local topSpeed = 5

local size = 1

local game_over = {}
function game_over.draw()
	love.graphics.print("game over")
end
function game_over.keypressed() end
function game_over.update() end

local menu = {}
function menu.draw()
	for i, map in pairs(maps) do
		local x = 0
		if i == selected then 
			x = 10
			love.graphics.setColor(0, 255, 0)
		else
			love.graphics.setColor(255, 255, 255)
		end
		love.graphics.print(map, x + 10, (i-1)*15 + 15)
	end
end
function menu.keypressed(key)
	if key == "down" then
		selected = math.min(#maps, selected + 1)
	elseif key == "up" then
		selected = math.max(1, selected - 1)
	elseif key == "return" then
		loadMap(maps[selected])
	end
end
function menu.update(dt) end

local game = {}
function game.draw()
	
	for x, column in pairs(info.tiles) do
		for y, tile in pairs(column) do
			love.graphics.setColor(0,0,255)
			love.graphics.points(x * 15, 200 + y * -15)
			love.graphics.setColor(255,255,255)
			love.graphics.print(tile, x * 15, 200 + y * -15)
			love.graphics.rectangle("line", x * 15, 200 + y * -15,15,15)
		end 
	end
	love.graphics.setColor(255,0,0)
	love.graphics.print("@", player.x * 15, 200 + player.y * -15)
	love.graphics.rectangle("line", player.x * 15, 200 + player.y * -15,15,15)
	love.graphics.setColor(0,255,0)
	for i, point in pairs(debug.points) do
		love.graphics.points(point[1] * 15, 200 + point[2] * -15)
	end
	debug.points = {}
end
function game.keypressed(key)
	if key == "space" then
		print("jump!")
		player.velocity.y = 12
	end
end
function game.update(dt)
	-- move enemies
	-- move character

	-- calculate x,y velocity
	player.velocity.y = player.velocity.y + gravity
	if love.keyboard.isDown("left") then
		player.velocity.x = math.max(-topSpeed, player.velocity.x - 0.5)
	elseif love.keyboard.isDown("right") then
		player.velocity.x = math.min(topSpeed, player.velocity.x + 0.5)
	else
		player.velocity.x = player.velocity.x - (player.velocity.x * 0.2)
	end

	-- calculate where the player will be moving to
	idx = player.x + (player.velocity.x * dt)
	idy = player.y + (player.velocity.y * dt)
	debug.points[#debug.points+1] = {idx, idy}

	local reset_x = player.x
	local reset_y = player.y
	-- check for collisions on the x axis
	if player.velocity.x > 0 and
		isSolid(info.tiles, idx, player.y, math.floor, math.ceil) then
			debug.points[#debug.points+1] = {idx + size,player.y}
			player.velocity.x = 0
			reset_x = math.floor(idx)
	elseif player.velocity.x < 0 and
		isSolid(info.tiles, idx, player.y, math.floor, math.ceil) then
			debug.points[#debug.points+1] = {idx,player.y}
			player.velocity.x = 0
			reset_x = math.ceil(idx)
			print(player.y, player.velocity.x)
	end

	-- check for collisions on the y axis
	if player.velocity.y > 0 and
		isSolid(info.tiles, player.x, idy, math.ceil, math.floor) then
			debug.points[#debug.points+1] = {player.x,idy+size}
			player.velocity.y = 0
			reset_y = math.floor(idy)
	elseif player.velocity.y < 0 and
		isSolid(info.tiles, player.x, idy, math.ceil) then
			debug.points[#debug.points+1] = {player.x,idy-size}
			player.velocity.y = 0
			reset_y = math.ceil(idy)
	end

	-- apply movement based on updated velocity values
	player.y = reset_y + (player.velocity.y * dt)
	player.x = reset_x + (player.velocity.x * dt)

	
	-- check death
	if player.y < 0 then
		-- we lost!
		responder = game_over
		
	end
	-- check winning
	end

function isSolid(tiles, x, y, x_round, y_round)
	x = x_round(x)
	y_round = y_round or x_round 
	y = y_round(y)
	
	column = tiles[x]
	if column == nil then return false end
	
	tile = column[y]
	if tile == nil then return false end
	return 
		tile == "#"
		or tile == "^"
		or tile == "m"
end

function love.load()
	maps = love.filesystem.getDirectoryItems("maps/")
	responder = menu
end

function love.keypressed(key)
	responder.keypressed(key)
end

function loadMap(map)
	print("loading map", map)
	local height = 0
	for line in love.filesystem.lines("maps/"..map) do
		if line:byte() == string.byte("-") then
			-- its a comment, do nothing
		elseif line:byte() == string.byte("@") then
			local key, value = line:match("@(.+) = (.+)")
			info.defines[key] = value
		elseif line:byte() == string.byte("$") then
			local key, value = line:match("$(.+) = (.+)")
			local values = {}
			for match in line:gmatch("([^,]+)") do
				table.insert(values, match)
			end
			info.defines[key] = values
		elseif line:len() ~= 0 then
			local row = {}
			for match in line:gmatch(".") do
				table.insert(row, match)
			end
			height = math.max(height, #row)
			table.insert(info.tiles, row)
		end
	end
	info.width = #info.tiles
	info.height = height
	print(info.height)
	responder = game
	print("start", info.defines["start-tile"])
	-- we need to find the start position
	player.x, player.y = get_start(info.tiles)
end

function get_start(tiles)
	for x, column in pairs(tiles) do
		for y, tile in pairs(column) do
			if tile == "@" then
				column[y] = " "
				return x, y
			end
		end 
	end
	return 1,1
end

function love.update(dt)
	responder.update(dt)
end

function love.draw()
	responder.draw()
end