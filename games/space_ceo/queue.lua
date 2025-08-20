local Queues = {
	head = {},
	_len = {},
	tail = {}
}

function Queues.push(name, object)
	local q = Queues
	local node = {
		obj = object,
		next = q.head[name]
	}
	q.head[name] = node
	if node.next ~= nil then
		node.next.prev = node
	end
	q._len[name] = (q._len[name] or 0) + 1
	if q.tail[name] == nil then
		q.tail[name] = node
	end
end

function Queues.pop(name, kind)
	local q = Queues
	if kind ~= nil and kind == "lifo" then
		local node = q.head[name]
		if node == nil then return end
		q.head[name] = node.next
		if node.next == nil then
			q.tail[name] = nil
		else
			node.next.prev = nil
		end
		q._len[name] = q._len[name] - 1
		return node.obj
	end
	local node = q.tail[name]
	if node == nil then return end
	q.tail[name] = node.prev
	if node.prev == nil then
		q.head[name] = nil
	else
		node.prev.next = nil
	end
	q._len[name] = q._len[name] -1
	return node.obj
end

function Queues.walk(name, fun, reverse)
	local node
	if reverse then
		node = Queues.tail[name]
	else
		node = Queues.head[name]
	end
	local count = 1
	
	while node ~= nil do
		local obj = node.obj
		local current = node
		if reverse then
			node = node.prev
		else
			node = node.next
		end
		local rm = function()
			if current.next ~= nil then
				current.next.prev = current.prev
			end
			if current.prev ~= nil then
				current.prev.next = current.next
			end
			if current == Queues.tail[name] then
				Queues.tail[name] = current.prev
			end
			if current == Queues.head[name] then
				Queues.head[name] = current.next
			end
			Queues._len[name] = Queues._len[name] - 1
		end
		if fun(obj, count, rm) == false then
			return
		end
		count = count + 1
	end
end

function Queues.cross(name, fn)
	local a = Queues.head[name]
	while a ~= nil do
		local b = a.next
		while b ~= nil do
			fn(a.obj,b.obj)
			b = b.next
		end
		a = a.next
	end
end

function Queues.len(name)
	return Queues._len[name]
end

return Queues