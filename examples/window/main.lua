

function love.load()

end

function love.mouseclicked(x,y)

end

local visible = false
function love.keypressed(key)
	if key == "1" then
		visible = not visible
	end
end

function draw_window(x, y, content)
	love.graphics.push()
	love.graphics.translate(x, y)
	local width, height = content:getDimensions()
	love.graphics.setColor({1,1,1})
	love.graphics.rectangle("line", 0, 0, width + 4, height + 4)
	love.graphics.setColor({0,0,0})
	love.graphics.rectangle("fill", 2, 2, width, height)
	love.graphics.setColor({1,1,1,1})
	love.graphics.draw(content,2,2)
	love.graphics.pop()
end

function love.draw()
	local canvas = love.graphics.newCanvas(200, 100)
	love.graphics.setCanvas(canvas)
	love.graphics.print("this is some content")
	love.graphics.setCanvas()

	love.graphics.print("this is covered up", 90, 100)
	if visible then
		draw_window(100, 100, canvas)
	end
end