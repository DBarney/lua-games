local Gravity = {
	G = 6.674*math.pow(10,-11)
}
function Gravity.calculate_force(a,a_weight,b,b_weight,name,name2)
	local dx = a.x - b.x
	local dy = a.y - b.y
	local distance = math.sqrt(math.pow(dx,2) + math.pow(dy,2))
	local force = Gravity.G * (a_weight*b_weight)/math.pow(distance, 2)
	local angle = math.atan2(dy,dx)
	return force, angle
end

return Gravity