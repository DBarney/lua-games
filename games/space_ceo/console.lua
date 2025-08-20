local Queues = require("queue")
local Global = require("global")
local Console = {
	offset = 0
}

function Console.log(message)
	Queues.push("console",{time=Global.now(),message=message})
	if Queues.len("console") > 100 then
		Queues.pop("console","fifo")
	end
end

function Console.draw(x,y,width,height)
	love.graphics.setColor({1,1,1})
	love.graphics.rectangle("line",x,y,width,height)
	local max = height/15 
	Queues.walk("console",function(log,count)
		if not Console.is_visible(count) then return end
		if count-Console.offset > max then return end
		local offset = 15*(count-Console.offset-1)
		love.graphics.print(string.format("%.1f: %s",log.time, log.message),x,y+offset)
	end,true)
end

function Console.scroll(amount)
	Console.offset = math.min(Queues.len("console") or 0,math.max(0,Console.offset + amount))
end

function Console.is_visible(line)
	return Console.offset < line
end

return Console