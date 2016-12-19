local bubbles = {}
local debug = true
local debugInfo = {}
local pop
function love.load()
	pop = love.audio.newSource("pop.mp3", "static")
	love.window.setFullscreen(true)
end

function love.update(dt)
	local check = love.math.random()
	debugInfo.check = check
	debugInfo.bubbleCount = #bubbles
	if check > 0.95 then
		bubbles[#bubbles + 1] = {
			x = love.math.random() * love.graphics.getWidth(),
			y = love.graphics.getHeight(),
			dy = -love.math.random() * 90 - 30,
			size = love.math.random() * 150 + 30,
			color = {love.math.random() * 255, love.math.random() * 255, love.math.random() * 255}
		}
	end

	for i, bubble in pairs(bubbles) do
		bubble.y = bubble.y + dt * bubble.dy
		if bubble.y < 0 then
			bubbles[i].color[#bubbles[i].color + 1] = 255
		end
	end
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	else
		local tmp = {}
		for i=2,#bubbles do
			if #bubbles[i].color == 3 then
				tmp[i-1] = bubbles[i]
			end
		end
		pop:rewind()
		pop:play()
		bubbles = tmp
	end
end

function love.draw()
	for _, bubble in pairs(bubbles) do
		love.graphics.setColor(bubble.color)
		love.graphics.circle('line', bubble.x, bubble.y, bubble.size)
	end

	if debug then
		love.graphics.setColor(255,255,255)
		debugInfo["FPS"] = love.timer.getFPS()
		local count = 1
		for key, value in pairs(debugInfo) do

			love.graphics.print(key .. ": " .. value, 10, count*20)
			count = count + 1
		end
	end
end
