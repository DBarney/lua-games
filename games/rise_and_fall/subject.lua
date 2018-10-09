local Subject = {}
local Subject_mt = {__index = Subject}
function Subject.new(seed)
	local s = generateAttributes(seed)
	setmetatable(s, Subject_mt)
	return s
end

local Reaction = {}
local Reaction_mt = {__index = Reaction}
function Reaction.new(name, amount, source, duration)
	local r = {
		name = name,
		amount = amount,
		source = source,
		duration = duration,
		time = 0,
	}
	setmetatable(r, Reaction_mt)
	return r
end

function Reaction:decay(dt)
	self.time = self.time + dt
end

function Reaction:timeLeft()
	return math.min(1 - self.time/self.duration, 1) -- cap it at 100%
end


local First = {"john", "sarah"}
local Last = {"johnson", "beth"}
local Title = {"lord", "lady"}
local Sexes = {"male", "female"}
local Traits = {"fighter", "peacemaker", "comedian", "serious", "dedicated", "distracted", "loyal", "incensere", "hateful", "jolly"}
local Preferences = {"lettuce", "flowers", "war", "peace", "fruit", "silence", "noise", "company", "solitude"}

function any(rng, set)
	local idx = rng:random(#set)
	return set[idx]
end

function generateAttributes(seed)
	print("seed "..seed)
	local attrs = {
		reactions = {},
	}
	local rng = love.math.newRandomGenerator(seed)
	attrs.rng = rng
	attrs.sex = any(rng, Sexes)
	attrs.traits = generateTraits(rng, rng:random(3))
	attrs.preferences = generatePreferences(rng, rng:random(3))
	attrs.name = generateName(rng)
	attrs.attitude = rng:random(10) - 5
	attrs.tolerance = rng:random(10)
	attrs.memory = rng:random(100)
	return attrs
end

function generateTraits(rng, count)
	local traits = {}
	for i = 1, count do
		local name = any(rng, Traits)
		traits[name] = rng:random(200) - 100
	end
	return traits
end

function generatePreferences(rng, count)
	local prefs = {}
	for i = 1, count do
		local name = any(rng, Preferences)
		prefs[name] = rng:random(200) - 100
	end
	return prefs
end

function generateName(rng)
	return any(rng, First).." "..any(rng, Last)
end


function Subject:update(dt)
	for i, reaction in pairs(self.reactions) do
		reaction:decay(dt)
		if reaction.duration - reaction.time <= 0 then
			self.reactions[i] = nil -- do we need to shift all reactions back one?
		end
	end
end

function Subject:react(res)
	for k,v in pairs(res) do
		local current = self.preferences[k]
		if current ~= nil then
			table.insert(self.reactions, Reaction.new(k, v, res, self.memory))
		end
	end
end

function Subject:getAttitude()
	local attitude = 0
	for _, reaction in pairs(self.reactions) do
		local current = self.preferences[reaction.name]
		if current ~= nil then
		print(current, reaction.amount, self.tolerance)
			local delta = math.abs(current - reaction.amount)
			if delta > self.tolerance then
				-- the reaction is negative
				attitude = attitude - (delta * reaction:timeLeft())
			else
				-- the reaction is positive.
				-- the closer it is to the original value, the more positive of an effect it has
				attitude = attitude + (1/(delta/10) * reaction:timeLeft())
			end
			
		end
	end
	return attitude
end



return Subject