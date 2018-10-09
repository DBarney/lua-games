local Choice = {}
local Choice_mt = {__index = Choice}

local Range = {}
local Range_mt = {__index = Range}
function Range.new(low,high)
	local r = {
		low = low,
		high = high,
	}
	setmetatable(r, Range_mt)
	return r
end

function Range:number()
	return love.math.random(self.low, self.high)
end

low = Range.new(1,2)
med = Range.new(2,5)
high = Range.new(5,10)

local choices = {
	{
		name = "the test of souls",
		display = "{name} demands that you prove your worthyness by submitting to the test",
		requirements = {
			owner = {
				comedian = {'>', 50}
			}
		},
		outcome = {
			lettuce = 80,
		}
	}
}

function Choice.new(subject)
	local c = {
		subject = subject,
	}
	setmetatable(c, Choice_mt)
	c.template = any(subject.rng, choices)
	return c
end


function Choice:keypressed(key)
	if key == 'y' then
		return self.template.outcome
	elseif key == 'n' then
		-- right now no one cares if you reject a choice
	end
end

function Choice:draw()
	love.graphics.print(self.template.display, 10, 25)
end

return Choice
