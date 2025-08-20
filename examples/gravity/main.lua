local shader
local board = love.graphics.newCanvas(8, 100)

function love.load()
	local content, err = love.filesystem.read(file)
	if err ~= nil then
		print(err)
		panic(err)
	end
	shader = love.graphics.newShader(content)
	shader:send("values", 8)
	shader:send("count", 2)
end

local time = 0
function love.update(dt)
	shader:send("dt", dt)
	
	love.graphics.setCanvas(canvas)
	love.graphics.setCanvas()
	local canvasData = love.image.newImage(canvas:getImageData()) 
end

function love.draw()
	love.graphics.setShader(shader)
	love.graphics.draw(canvas)
	love.graphics.setShader()
	time = 0
end