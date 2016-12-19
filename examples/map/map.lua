local Map = {}
local Map_mt = { __index = Map }

function Map.create()
	local obj = {
		ready = false,
		tiles = {},
		info = {
			tileHeight = 32,
			tileWidth = 32,
		},
		x = 0,
		y = 0,
		view_x = 0,
		view_y = 0
	}
	setmetatable(obj, Map_mt)
	return obj
end

function Map:init(path, x, y, width, height, tiler)
	for line in love.filesystem.lines("maps/"..path..".map") do
		if line:byte() == string.byte("-") then
			-- its a comment, do nothing
		elseif line:byte() == string.byte("@") then
			local key, value = line:match("@(.+) = (.+)")
			self.info[key] = value
		elseif line:byte() == string.byte("$") then
			local key, value = line:match("$(.+) = (.+)")
			local values = {}
			for match in line:gmatch("([^,]+)") do
				table.insert(values, match)
			end
			self.info[key] = values
		elseif line:len() ~= 0 then
			local row = {}
			for match in line:gmatch(".") do
				table.insert(row, match)
			end
			table.insert(self.tiles, row)
		end
	end
	self.ready = true
	if self.info.columns == nil then
		self.info.columns = #self.tiles[1]
	end
	if self.info.rows == nil then
		self.info.rows = #self.tiles
	end
	self.viewportWidth = width
	self.viewportHeight = height
	self.x = x
	self.y = y
	self.tiler = tiler
end

function Map:scroll(dx, dy)
	self.view_x = math.min(math.max(self.view_x + dx, 0), self.info.columns * self.info.tileWidth - self.viewportWidth)
	self.view_y = math.min(math.max(self.view_y + dy, 0), self.info.rows * self.info.tileHeight - self.viewportHeight)
end

function Map:draw()
	if self.ready then
		for row=1, self.info.rows do
			for column=1, self.info.columns do
				local x = (column - 1) * self.info.tileWidth - self.view_x
				local y = (row - 1) * self.info.tileHeight - self.view_y
				if x > -self.info.tileWidth and x < self.viewportWidth  and y > -self.info.tileHeight and y < self.viewportHeight then
					local tile = self.tiles[row][column]
					self.tiler:draw(tile, x + self.x , y + self.y, self.info.tileHeight, self.info.tileWidth)
				end
			end
		end
	end
	love.graphics.setColor(255,255,255)
	love.graphics.rectangle('line', self.x, self.y, self.viewportHeight, self.viewportWidth)
end

return Map
