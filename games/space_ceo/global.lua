local Global = {
	time = 0,
}

function Global.now()
	return Global.time
end

function Global.add_delta(delta)
	Global.time = Global.time + delta
end

return Global