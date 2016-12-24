local Asteroids = require("asteroids")
local Base = require("base")
local Robots = require('content.robots')
local Jobs = require('content.jobs')
local worker = require('dispatch.worker')
local Dispatch = {
	jobs = {},
	idle = {},
	active = {}
}

function Dispatch:newJob(name, targets)
	local job = Jobs[name]
	if job ~= nil then
		-- TODO sort by priority
		self.jobs[#self.jobs + 1] = {job, targets}
	end
end

function Dispatch:newWorker()
	print(worker)
	local w = worker.new(Base.x, Base.y)
	self.idle[#self.idle + 1] = w
end

function Dispatch:update(dt, dx, dy)
	-- do some job assignments
	for i, idler in pairs(self.idle) do
		if #self.jobs > 0 then
			print(idler, idler.assign)
			idler:assign(unpack(self.jobs[1]))
			self.jobs[1] = nil
			self.active[#self.active + 1] = idler
			self.idle[i] = nil
		end
	end
	-- process job updates
	for _,w in pairs(self.active) do
		w:update(dt, dx, dy)
	end
end

function Dispatch:draw(debug, width, height)
	for _,w in pairs(self.active) do
		w:draw(debug, width, height)
	end
end

return Dispatch
