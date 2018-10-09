clock = require('clock')
Choice = require('choice')
Empire = require('empire')
Subject = require('subject')

local multiplier = 1
local choice = nil
local subjects = {}
local selected = 1
local rng = love.math.newRandomGenerator(1)

function love.load()
	for i = 1 ,10 do
		subjects[i] = Subject.new(rng:random(1000000000)) -- got to be a better way to do this
	end
end

function love.update(dt)
	clock:update(dt * multiplier)
	for _, subject in pairs(subjects) do
		subject:update(dt)
	end
end

function love.keypressed(key)
	if key == '[' then
		multiplier = 1
	elseif key == ']' then
		multiplier = 60
	elseif key == '\\' then
		multiplier = 60*60
	elseif key == "left" then
		selected = math.max(1, selected - 1)
	elseif key == "right" then
		selected = math.min(#subjects, selected + 1)
	elseif key == 'r' and choice == nil then
		local subject = any(rng, subjects)
		choice = Choice.new(subject)
	end

	if choice ~= nil then
		local res = choice:keypressed(key)
		if res ~= nil then
			for _, subject in pairs(subjects) do
				subject:react(res)
			end
			choice = nil
		end
	end

end

function love.draw()
	love.graphics.print(clock:date(), 10, 10)
	love.graphics.print(selected, 10, 50)
	if choice ~= nil then
		choice:draw()
	end
	local i = 0
	for k, v in pairs(Empire.resources) do
		love.graphics.print(k .. ": " .. v, 0, i)
		i = i + 15
	end
	local subject = subjects[selected]
	love.graphics.print(subject.name, 500, 0)
	local count = 1
	for k, v in pairs(subject.traits) do
		love.graphics.print(k ..": ".. v, 515, count * 15)
		count = count + 1
	end
	for k, v in pairs(subject.preferences) do
		love.graphics.print(k ..": ".. v, 515, count * 15)
		count = count + 1
	end
	love.graphics.print("mood: ".. subject:getAttitude(), 515, count * 15)
end 