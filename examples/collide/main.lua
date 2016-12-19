local backgrounds = {}
local tiles = {}
local sprites = {}
local effects = {}

local map = {
	"____________________",
	"_                  _",
	"_     __           _",
	"_        __        _",
	"_            __    _",
	"_                  _",
	"____________________",
	tileHeight = 32
}

function map:isSolid(x, y)
	x = math.floor(x / self.tileHeight)
	y = math.floor(y / self.tileHeight)
	return self[y]:byte(x) == string.byte("_")
end

local Sprite = {}
local Sprite_mt = { __index = Sprite }

function Sprite:create()
    local new_inst = {
			x = 0,
			y = 0,
			red = 0,
			green = 0,
			blue = 0,
			width = 0,
			height = 0,
		}
    setmetatable(new_inst, Sprite_mt)
    return new_inst
end

function Sprite:move(dx, dy, canMove)
	-- check each of the four points for collitions
	if dx > 0 then
		if canMove(self.x + dx + self.width, self.y) and canMove(self.x + dx + self.width, self.y + self.height) then
			self.x = self.x + dx
		end
	elseif dx < 0 then
		if canMove(self.x + dx, self.y) and canMove(self.x + dx, self.y + self.height)then
			self.x = self.x + dx
		end
	end
	if dy > 0 then
		if canMove(self.x, self.y + dy + self.height) and canMove(self.x + self.width, self.y + dy + self.height) then
			self.y = self.y + dy
		end
	elseif dy < 0 then
		if canMove(self.x, self.y + dy) and canMove(self.x + self.width, self.y + dy) then
			self.y = self.y + dy
		end
	end
end

function Sprite:draw()
	love.graphics.setColor(self.red, self.green, self.blue)
	love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
end

local player = Sprite:create()

local colors = {}
colors[string.byte("_")] = {100,100,100}
colors[string.byte(" ")] = {255,255,255}

function love.load()
	player.tileX = 2
	player.tileY = 4
	player.x = player.tileX * map.tileHeight
	player.y = player.tileY * map.tileHeight
	player.speed = 60
	player.red = 255
	player.blue = 255
	player.width = map.tileHeight * .9
	player.height = map.tileHeight * .9
end

function love.update(dt)
	local dx, dy = 0, 0
	if love.keyboard.isDown('left') then
		dx = dx - (player.speed * dt)
	end
	if love.keyboard.isDown('right') then
		dx = dx + (player.speed * dt)
	end
	if love.keyboard.isDown('up') then
		dy = dy - (player.speed * dt)
	end
	if love.keyboard.isDown('down') then
		dy = dy + (player.speed * dt)
	end
	player:move(dx,dy,function(dx,dy) return not map:isSolid(dx,dy) end)
end

function love.draw()

	local rows = #map
	local columns = #map[1]

	for row=1, rows do
		for column=1, columns do
			local tile = map[row]:byte(column)
			local color = colors[tile]
			love.graphics.setColor(color[1], color[2], color[3])
			love.graphics.rectangle('fill', column * map.tileHeight, row * map.tileHeight, map.tileHeight, map.tileHeight)
		end
	end
	player:draw()
	love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
end
