Tween = require("tween")
Animation = require("animation")

local debug = true

local color = {
	red = 0,
	blue = 0,
	green = 0,
	x = 10,
	y = 100,
	scale = 1
}

local animation
function love.load()
	animation = Animation.create(
		Tween.create(1, color, {red = 255, y = 200,scale = 1.5}),
		Tween.create(1, color, {blue = 255,x = 100}),
		Tween.create(2, color, {red = 0, y = 100, scale = 1}),
		Tween.create(1, color, {blue = 0,x=10})
	)
end

function love.update(dt)
	animation:update(dt)
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
end

function love.draw()
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
	love.graphics.scale(color.scale)
	love.graphics.setColor(color.red, color.green, color.blue)
	love.graphics.print("This is a test", color.x, color.y)
end
