local clock = require('clock')
local queue = {
	head = nil
}

function queue:enqueue(cb, after)
	event = {
		time = clock.time + after,
		cb = cb
	}
	if self.head == nil then
		self.head = event
		return
	end
	local prev = nil
	local current = self.head
	while current ~= nil do
		if current.time > event.time then
			break
		end
		prev = current
		current = current.next
	end
	if current == self.head then
		self.head = event
	end
	if prev ~= nil then
		prev.next = event
	end
	event.next = current
end

function queue:run()
	local time = clock.time
	while self.head ~= nil and self.head.time < time do
		local event = self.head
		self.head = self.head.next
		-- reset the clock timer to the exact time they should have ran at
		clock.time = event.time
		event.cb()
	end
	-- reset back to the correct time
	clock.time = time
end

return queue
