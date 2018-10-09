local FEL = require('FEL')
local SUIT = require('SUIT')

local player = {
	loans = {
		amount = 5000000,
		rate = 0.05,
	},
	cash = 5000000,
	jobs = {},
}

local events = FEL:new()
local job_board = SUIT.new()
function love.load()

end

local time = 0
function love.update(dt)
	time = time + dt
	events:get(time, function(at, cb)
		-- we set the time to the time the cb should have been called.
		local real_time = time
		time = at
		cb()
		-- and reset to actual time here.
		time = real_time
	end)
	job_board.layout:reset(15,15)
	if job_board:Button("testing", 15,15,300,30).hit then
		print("button was pushed")
	end
end

function love.keypressed(key)
	if key == 'ret' then
		-- start working on job
		events:add(time+10, function() player.cash = player.cash + 10000 end)
	else
	end
	events:add(time+1, function() print(key) end)
end

function love.draw()
	love.graphics.print(time)
	job_board:draw()
end
