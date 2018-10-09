local queue = require('queue')
local Worker = require('worker')
local Store = require('store')
local Jobs = require('jobs')

local w = Worker.new()

function love.load()
end

function love.update(dt)
	local done = w:update(dt, queue)
	if done ~= nil then
		for key,amount in pairs(done.produces) do
			Store[key] = (Store[key] or 0) + amount
		end
	end
end

function love.keypressed(key)
	local job = Jobs[key]
	if job == nil then
		return
	end

	for key,need in pairs(job.requirements) do
		if (Store[key] or 0 ) < need then
			return
		end
	end

	for key,need in pairs(job.requirements) do
		Store[key] = Store[key] - need
	end

	queue:add({
		duration = job.duration,
		description = job.description,
		produces = job.produces,
	})
end

function love.draw()
	if w.job ~= nil then
		love.graphics.print("working on " .. w.job.description .. " time: " .. string.format("%.1f", w.job.duration), 10, 20)
	end
	if queue.head ~= nil then
		love.graphics.print("next job " .. queue.head[1].description, 10, 40)
	end

	local count = 1
	for key, value in pairs(Store) do
		love.graphics.print(key .. ": " .. value, 10, 40 + count*20)
		count = count + 1
	end
end
