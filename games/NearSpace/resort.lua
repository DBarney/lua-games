local queue = require('queue')

local resort = {
		name = "solar palace",
		money = 200,
		expenses = 0,
		reputation = 2,
		activities = {
			{
				cost = 5,
				name = "skiing",
				waiting = {}
			},
			{
				cost = 0,
				name = "down time",
				waiting = {}
			},
			{
				cost = 10,
				name = "fine dining",
				waiting = {}
			}
		},
		advertising = {
			{
				name = "simple website",
				reputation = 0.5,
				max_reputation = 1,
				cost = 100
			}
		},
		loans = {
			{
				amount = 200,
				rate = 0.07}
		},
		people_leaving = {},
		people = {},
		population = 0,
		max_population = 20
}

function resort:calculateExpenses()
	local expenses = self.money
	for _, loan in pairs(self.loans) do
		self.money = self.money - loan.amount * loan.rate
	end

	for i, ad in pairs(self.advertising) do
		if self.money < ad.cost then
			self.advertising[i] = nil
		else
			self.money = self.money - ad.cost
		end
	end
	self.expenses = expenses - self.money
	queue:enqueue(function() resort:calculateExpenses() end, 60*60*24)
end

function resort:calculateBookings()
	-- this needs to be more accurate
	return math.floor(math.min(self.reputation, self.max_population - self.population))
end

function resort:update(dt)
	-- decay old reputation
	self.reputation = math.max(self.reputation * (1 - 0.01 * dt), 0)

	-- apply new ad reputation
	for _, ad in pairs(self.advertising) do
		if self.reputation < ad.max_reputation then
			self.reputation = math.min(self.reputation + ad.reputation * dt, ad.max_reputation)
		end
	end
end

function resort:checkIn(person)
	self.people[person.id] = person
	person.state = {
		name = "unpacking"
	}
	queue:enqueue(function() next_activity(person) end, 60*30)
	resort.population = resort.population + 1
end

function next_activity(person)
	activity = any(resort.activities)
	activity.waiting[person.id] = person
end

function leave(id)
	return function()
		local person = resort.people[id]
		resort.reputation = resort.reputation + (person.satisfaction - 20) * person.influence
		resort.people[id] = nil
		resort.people_leaving[id]= person
	end
end

return resort
