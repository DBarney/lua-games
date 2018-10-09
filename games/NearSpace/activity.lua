local entertainment = require('contents.entertainment')

local Activity = {}
local Activity_mt = {__index = Activity}

function Activity:addPerson(person)
	self.waiting[person.id] = {
		time = 0,
		person = person
	}
end

function Activity:udpate(dt)
	for id, person in pairs(self.people) do
		person[id].time = person.time + dt
		if person[id] > self.activity.druation then
			-- need to do next activity
			-- person[id].person
			-- calculate satisfaction
			person.satisfaction = person.satisfaction + self.activity.satisfaction
			self.people[id] = nil
			self.active_count = self.active_count - 1
		end
	end
	for id, person in pairs(self.waiting) do
		if self.active_count = self.entertainment.max then
			return
		end
		self.active_count = self.active_count + 1
		self.waiting[id] = nil
		self.people[id] = person
	end
end


return function(name)
	local a = {
		waiting = {},
		people = {},
		active_count = 0,
		activity = entertainment[name]
	}
	setmetatable(a, Activity_mt)
	return a
end
