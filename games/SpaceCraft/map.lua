local Map = {}

function Map:init(...)
	self.drawables = {...}
end

function Map:draw(width, height)
	love.graphics.push()
	-- do some mappy things here
	love.graphics.scale(0.05)
	love.graphics.translate(width, height)
	for _, obj in pairs(self.drawables) do
		obj:draw(false, 100)
	end
	love.graphics.pop()
end


return Map
