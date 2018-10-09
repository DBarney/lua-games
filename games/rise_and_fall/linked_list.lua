local LinkedList = {}
local LinkedList_mt = {__index = LinkedList}
function LinkedList.new(elem)
	local l = {
		elem = elem,
	}
	setmetatable(l, LinkedList_mt)
	return l
end

function LinkedList:Push(elem)
	local node = LinkedList.new(elem)
	if self.next ~= nil then
		self.next.prev = node
	end
	node.next = self.next
	self.next = node
	node.prev = self
	print("adding in ".. elem.name)
	return node
end

function LinkedList:Remove()
	if self.prev ~= nil then
		self.prev.next = self.next
	end
	if self.next ~= nil then
		self.next.prev = self.prev
	end
end

function LinkedList:Each(f)
	local node = self.next
	local i = 1
	while node ~= nil do
		f(node.elem, i, node)
		node = node.next
		i = i + 1
	end
end

return LinkedList