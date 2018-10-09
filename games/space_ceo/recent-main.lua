local FEL = require('FEL')
local SUIT = require('SUIT')

local player = {
	cash = 5000000,
	inv = {}
}

local events = FEL:new()

local idlers = {
	dan = {speed = 1}
}
local workers = {}
local jobs = {}

function love.load()

end

local time = 0
function love.update(dt)
	time = time + dt
	-- process all events
	events:get(time, function(at, cb, args)
		-- we set the time to the time the cb should have been called.
		local real_time = time
		time = at
		cb(unpack(args))
		-- and reset to actual time here.
		time = real_time
	end)

	-- assign jobs to workers
	for i, idler in pairs(idlers) do
		local job = jobs[#jobs]
		if job == nil then
			break
		end
		if player.cash < job.cost then
			break
		end
		print("grabbed a job")
		player.cash = player.cash - job.cost
		jobs[#jobs] = nil
		idler.job = job
		idlers[i] = nil
		workers[#workers + 1] = idler

		events:add(time + job.duration / idler.speed, function(worker, job)
			print("finished job", worker.job.name)
			for reward, amount in pairs(worker.job.rewards) do
				player.inv[reward] = (player.inv[reward] or 0) + amount
			end
			worker.job = nil
			idlers[#idlers + 1] = worker
		end, idler)
	end
end

function love.keypressed(key)
	if key == 'n' then
		print("jumping to next event")
		-- goto the next time
		time = events:nextTime()
	elseif key == '1' then
		print('add a job to work on')
		jobs[#jobs + 1] = {
			name = "do something",
			duration = 10,
			cost = 100,
			rewards = {
				iron = 10
			}
		}
	end
end

function love.draw()
	love.graphics.print(time)
	love.graphics.print(player.cash, 0, 15)
	local count = 0
	for name, amount in pairs(player.inv) do
		love.graphics.print(name .. ": ".. amount, 0, 15 * count + 30)
		count = count + 1
	end
end
