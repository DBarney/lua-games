local clock = {
	time = 0
}

function clock:update(dt)
	self.time = self.time + dt
end

function clock:second()
	return math.floor(self.time) % 60
end

function clock:minute()
	return math.floor(self.time / 60) % 60
end

function clock:hour()
	return math.floor(self.time / (60 * 60) ) % 24
end

function clock:day()
	return math.floor(self.time / (60 * 60 * 24) ) % 356
end

function clock:year()
	return math.floor(self.time / (60 * 60 * 24 * 356))
end

function clock:date()
	return "day " .. self:day() .. " @ " .. self:hour() .. ":" .. self:minute() .. ":" .. self:second()
end


return clock
