local Window = {}

local Window.confirm(text, ok, cancel)
	return {
		text = text,
		ok = ok,
		cancel = cancel
	}
end

return Window