function love.load()
	local data, size = love.filesystem.read("alpha.txt")
	img = love.graphics.newImage("texture.png")
end

function love.update(dt)

end

function love.keypressed(key)

end

function love.draw()
	love.graphics.draw(img)
end
