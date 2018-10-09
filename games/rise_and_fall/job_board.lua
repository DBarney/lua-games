local List = require('linked_list')
local JobBoard = {
	job = nil,
	jobs = List.new(),
	enabled_count = 0,
}
JobBoard.job = JobBoard.job

function JobBoard:update(dt)
	local part = dt / self.enabled_count
	self.jobs:Each(function(job, i, node)
		if not job.enabled then
			return
		end
		if not job.finished then
			job.last_update = part
			job.duration = job.duration + part
			job.finished = job.duration >= job.required_time
		else 
			job.duration = job.duration + dt
			if job.duration - job.required_time > 5 then 
				node:Remove()
				self.enabled_count = self.enabled_count - 1
				-- reset the pointer to the first element of the list
				if node == self.node then
					self.node = self.jobs.next
				end
			end
		end
	end)
end

function JobBoard:SelectPrev()
	if self.node == nil or self.node.prev == nil or self.node.prev == self.jobs then
		return
	end
	self.node = self.node.prev
end

function JobBoard:SelectNext()
	if self.node == nil or self.node.next == nil then
		return
	end
	self.node = self.node.next
end

function JobBoard:ToggleJob()
	if self.node == nil then
		return
	end
	self.node.elem.enabled = not self.node.elem.enabled
	if self.node.elem.enabled then
		self.enabled_count = self.enabled_count + 1
	else
		self.enabled_count = self.enabled_count - 1
	end
end

function JobBoard:IncreaseAllocation()

end

function JobBoard:DecreaseAllocation()

end

function JobBoard:AddJob(job)
	job.enabled = false
	job.finished = false
	job.duration = 0
	job.last_update = 0
	node = self.jobs:Push(job)
	if self.node == nil then
		self.node = node
	end
end

function JobBoard:Selected()
	return self.node.elem
end

return JobBoard