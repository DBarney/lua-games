state = require("state")

local debug = true

local menu = state.create()
local game = state.create()

local currentState = menu
function love.load()
	print(menu,game,game.objects)
	menu:bind(game, "space")
	game:bind(menu, "escape")

	menu.objects[1] = {
		draw = function()
			love.graphics.setColor(255,0,255)
			love.graphics.print("We are at the menu", 10, 40)
			love.graphics.print("Press spacebar to start", 10, 60)
		end
	}
	game.objects[1] = {
		draw = function()
			love.graphics.setColor(255,0,255)
			love.graphics.print("Playing a game!", 10, 40)
			love.graphics.print("Pres esc to stop", 10, 60)
		end
	}
end

function love.update(dt)
	nextState = currentState:update(dt)
	if nextState ~= nil then
		currentState = nextState
	end
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
  nextState = currentState:keypressed(key)
	if nextState ~= nil then
		currentState = nextState
	end
end

function love.draw()
	currentState:draw()
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
end
