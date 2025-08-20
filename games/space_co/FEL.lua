-- a Future Event List is an efficient way to store data ordered according to a timestamp. 
local FEL = {}
local FEL_mt = {__index = FEL}

function FEL:new()
	local f = {
		head = nil
	}
	setmetatable(f, FEL_mt)
	return f
end

function FEL:add(time, object, ...)
	node = {
		time = time,
		object = object,
		args = {...}
	}
	-- emtpy queue, just set and return
	if self.head == nil then
		self.head = node
		return
	end

	-- loop through the stack until the right location is found to insert the object
	local prev = nil
	local current = self.head
	while current ~= nil do
		-- found the right spot
		if current.time > node.time then break end
		
		prev = current
		current = current.next
	end

	-- the proper place could have been at the front of the queue
	if current == self.head then
		self.head = node
	end

	-- makesure to tie the prev to the new next
	if prev ~= nil then
		prev.next = node
	end

	-- and tie the new next back in
	node.next = current
end

function FEL:get(time, cb)
	-- move the head forward one at a time incase new objects need to be stored
	-- it is safe to iterate this way while objects are inserted.
	while self.head ~= nil and self.head.time <= time do
		local event = self.head
		self.head = self.head.next
		-- we pass the time the object was stored at
		cb(event.time, event.object, event.args)
	end 
end

function FEL:nextTime()
	return (self.head and self.head.time) or 0
end

function FEL:clear()
	self.head = nil
end

return FEL
