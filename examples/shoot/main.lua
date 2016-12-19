local bullets = {}

local map = {
	"____________________",
	"_      _           _",
	"_          _       _",
	"_                  _",
	"_                  _",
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
	local moved = true
	if dx > 0 then
		if canMove(self.x + dx + self.width, self.y) and canMove(self.x + dx + self.width, self.y + self.height) then
			self.x = self.x + dx
		else
			moved = false
		end
	elseif dx < 0 then
		if canMove(self.x + dx, self.y) and canMove(self.x + dx, self.y + self.height)then
			self.x = self.x + dx
		else
			moved = false
		end
	end
	if dy > 0 then
		if canMove(self.x, self.y + dy + self.height) and canMove(self.x + self.width, self.y + dy + self.height) then
			self.y = self.y + dy
		else
			moved = false
		end
	elseif dy < 0 then
		if canMove(self.x, self.y + dy) and canMove(self.x + self.width, self.y + dy) then
			self.y = self.y + dy
		else
			moved = false
		end
	end
	return moved
end

function Sprite:draw()
	love.graphics.setColor(self.red, self.green, self.blue)
	love.graphics.rectangle('fill', self.x, self.y, self.width, self.height)
end

local colors = {}
colors[string.byte("_")] = {100,100,100}
colors[string.byte(" ")] = {255,255,255}

function love.load()
end

function love.update(dt)
	for i, bullet in pairs(bullets) do
		bullet.dead = not bullet:move(100 * dt,0,function(dx,dy) return not map:isSolid(dx,dy) end)
	end
	tmp = bullets
	bullets = {}
	local count = 0
	for i, bullet in pairs(tmp) do
		if not bullet.dead and count < 10 then
			count = count + 1
			bullets[#bullets +1] = bullet
		end
	end
end

function love.keypressed(key)
   if key == "space" then
		 for i=1,3 do
			 b = Sprite:create()
			 b.x = 64
			 b.y = 32 + i * 32
			 b.red = 255
			 b.width = 5
			 b.height = 5
			 bullets[#bullets +1] = b
		 end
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
			love.graphics.rectangle('fill', column * map.tileHeight, row * map.tileHeight, map.tileHeight, map.tileHeight)
		end
	end
	for _, bullet in pairs(bullets) do
		bullet:draw()
	end
	love.graphics.setColor(255,255,255)
	love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
end
