Tween = require("tween")
Animation = require("animation")
Character = require("character")

local debug = true

local character = Character.create("Loke.png", 16, 24, {
	idle = {1,1},
	jump1 = {3,4},
	jump2 = {2,4},
	laugh1 = {4,4},
	laugh2 = {5,4},
	uw1 = {0,0},
	uw2 = {1,0},
	uw3 = {2,0},
	dw1 = {0,1},
	dw2 = {1,1},
	dw3 = {2,1},
	lw1 = {0,2},
	lw2 = {1,2},
	lw3 = {2,2},
	rw1 = {0,3},
	rw2 = {1,3},
	rw3 = {2,3}
}, "idle" )

local t = 0.3
local walkUp = Animation.create(
	Tween.create(t, character, {currentTile = "uw1"}),
	Tween.create(t, character, {currentTile = "uw2"}),
	Tween.create(t, character, {currentTile = "uw3"}),
	Tween.create(t, character, {currentTile = "uw2"})
)

local walkLeft = Animation.create(
	Tween.create(t, character, {currentTile = "lw1"}),
	Tween.create(t, character, {currentTile = "lw2"}),
	Tween.create(t, character, {currentTile = "lw3"}),
	Tween.create(t, character, {currentTile = "lw2"})
)

local walkRight = Animation.create(
	Tween.create(t, character, {currentTile = "rw1"}),
	Tween.create(t, character, {currentTile = "rw2"}),
	Tween.create(t, character, {currentTile = "rw3"}),
	Tween.create(t, character, {currentTile = "rw2"})
)

local walkDown = Animation.create(
	Tween.create(t, character, {currentTile = "dw1"}),
	Tween.create(t, character, {currentTile = "dw2"}),
	Tween.create(t, character, {currentTile = "dw3"}),
	Tween.create(t, character, {currentTile = "dw2"})
)

local jump = Animation.create(
	Tween.create(0.1, character, {currentTile = "jump1"}),
	Tween.create(0.1, character, {currentTile = "jump2"})
)

local laugh = Animation.create(
	Tween.create(0.1, character, {currentTile = "laugh1"}),
	Tween.create(0.1, character, {currentTile = "laugh2"})
)

local movie = Animation.create(
	4,
	Animation.create(1, walkRight),
	Animation.create(1, walkLeft),
	Animation.create(2, laugh)
)

local animation
function love.load()
end

function love.update(dt)
	if movie ~= nil then
		if not movie:update(dt) then
			return
		else
			movie = nil
		end
	end
	if love.keyboard.isDown('up') then
		if animation ~= walkUp then
			animation = walkUp
			animation:reset()
	end
	elseif love.keyboard.isDown('down') then
		if animation ~= walkDown then
			animation = walkDown
			animation:reset()
	end
	elseif love.keyboard.isDown('left') then
		if animation ~= walkLeft then
			animation = walkLeft
			animation:reset()
		end
	elseif love.keyboard.isDown('right') then
		if animation ~= walkRight then
			animation = walkRight
			animation:reset()
		end
	elseif animation == jump then

	else
		if animation == walkRight then
			character.currentTile = "rw2"
		elseif animation == walkLeft then
			character.currentTile = "lw2"
		elseif animation == walkUp then
			character.currentTile = "uw2"
		elseif animation == walkDown then
			character.currentTile = "dw2"
		else
			character.currentTile = "dw2"
		end
		animation = nil
	end
	if animation ~= nil then
		animation:update(dt)
	end
end

function love.keypressed(key)
	if key == '`' then
		debug = not debug
	end
	if key == 'space' then
		animation = jump
		animation:reset()
	end
end

function love.draw()
	if debug then
		love.graphics.setColor(255,255,255)
		love.graphics.print("FPS: "..love.timer.getFPS(), 10, 20)
	end
	love.graphics.scale(10)
	character:draw(20, 20)
end
