local FEL = require('FEL')
local SUIT = require('SUIT')

local player = {
	loans = {
		amount = 5000000,
		rate = 0.05,
	},
	cash = 5000000,
	jobs = {},
	explorers = {},
	miners = {},
}

local todo = {
	explore = {
		description = "find new oportunities to mine",
		cost = 100000,
		time = 4,
		failure = 0.10
	},
	mine = {
		description = "mine found oportunities",
		cost = 1000,
		time = 3,
		failure = 0.25
	},
	build = {
		description = "build buildings with materials",
		cost = 50000,
		time = 2,
		failure = 0.01
	}
}

local working = {}

local done = {}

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
	job_board:Label("money $" .. player.cash, job_board.layout:row(100,50))
	for name, job in pairs(done) do
		if job_board:Button("collect $", {id = name .. "done"}, job_board.layout:row(50,25)).hit then
			done[name] = nil
		end
		job_board:Label(job.description, job_board.layout:nextCol(50,25))
	end
	for name, job in pairs(working) do
		job_board:Label("working", job_board.layout:row(50,25))
		job_board:Label(job.description, job_board.layout:nextCol(50,25))
	end
	for name, job in pairs(todo) do
		if job_board:Button("work", {id = name}, job_board.layout:row(50,25)).hit then
			todo[name] = nil
			working[name] = job
			player.cash = player.cash - job.cost
			events:add(time + job.time, function()
				working[name] = nil
				done[name] = job
			end)
		end
		job_board:Label(job.description, job_board.layout:nextCol(50,25))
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
