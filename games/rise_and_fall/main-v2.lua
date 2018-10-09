local JobBoard = require('job_board')
local Job = require('job/job')

local scale = 1

function love.load()
	
end

function love.update(dt)
	local scaled = dt * scale
	JobBoard:update(scaled)
end

function love.keypressed(key)
	if key == 'down' then
		JobBoard:SelectNext()
	elseif key == 'up' then
		JobBoard:SelectPrev()
	elseif key == 'left' then
		JobBoard:DecreaseAllocation()
	elseif key == 'right' then
		JobBoard:IncreaseAllocation()
	elseif key == 'return' then
		JobBoard:ToggleJob()

	elseif key == 'space' then
		job = Job.new()
		JobBoard:AddJob(job)
		
	elseif key == '[' then
		scale = 1
	elseif key == ']' then
		scale = 60
	elseif key == '\\' then
		scale = 60*60
	else
		print("skipping " .. key)
	end
end

function love.draw()
	love.graphics.setColor(255,255,255)
	-- do some stuff
	
	JobBoard.jobs:Each(function(job, i)
		if JobBoard:Selected() == job then
			love.graphics.setColor(255,255,255)
			love.graphics.print("*", 0, i * 15)
		end
		if job.finished then
			love.graphics.setColor(0,0,255)
		elseif job.enabled then
			love.graphics.setColor(0,255,0)
		else
			love.graphics.setColor(255,0,0)
		end
		love.graphics.print(job.name .. " " .. job.duration .. " " .. job.last_update, 15, i * 15)
	end)
end