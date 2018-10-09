local Worker = {}
local Worker_mt = {__index = Worker}

function Worker.new()
	local w = {}
	setmetatable(w, Worker_mt)
	return w
end

function Worker:update(dt, queue)
	if self.job == nil then
		self.job = queue:out()
		return
	end
	self.job.duration = math.max(self.job.duration - dt, 0)
	if self.job.duration == 0  then
		local done = self.job
		self.job = queue:out()
		return done
	end
end

return Worker
