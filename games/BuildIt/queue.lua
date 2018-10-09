local Queue = {
	depth = 0
}

function Queue:add(job)
	self.head = {job,self.head}
	self.depth = self.depth + 1
end

function Queue:out()
	if self.head == nil then
		return
	end
	self.depth = self.depth - 1
	local elem = self.head[1]
	self.head = self.head[2]
	return elem
end

return Queue
