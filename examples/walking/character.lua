local Character = {}
local Character_mt = { __index = Character}

function Character.create(sheet, width, height, images, start)
	local obj = {
		sprites = {},
		tileWidth = width,
		tileHeight = height,
		currentTile = start
	}
	setmetatable(obj, Character_mt)

	tilesetImage = love.graphics.newImage("sheets/" .. sheet)
  tilesetImage:setFilter("nearest", "nearest")

	for key, info in pairs(images) do
		obj.sprites[key] = love.graphics.newQuad(info[1] * (obj.tileWidth + 1), info[2] * (obj.tileHeight + 1), obj.tileWidth, obj.tileHeight,
    tilesetImage:getWidth(), tilesetImage:getHeight())
	end
	obj.batch = love.graphics.newSpriteBatch(tilesetImage, 1)
	return obj
end

function Character:draw(x, y)
	self.batch:clear()
	local tile = self.sprites[self.currentTile]
	self.batch:add(tile, x, y)
	self.batch:flush()
	love.graphics.draw(self.batch)
end

return Character
