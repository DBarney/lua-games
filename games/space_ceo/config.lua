return function(file)
    print("loading config", file)                             
    local config = {}
    local prev_table                                 
    for line in love.filesystem.lines("config/"..file) do    
        if line:byte() == string.byte("#") then           
            -- its a comment, do nothing                  
        elseif line:byte() == string.byte("@") then       
            local key = line:match("@(.+)") 
            prev_table = {}
            config[key] = prev_table                 
        elseif line:byte() == string.byte("-") then       
            local key, value = line:match("- (.+):(.+)")
            if value:byte() == string.byte("#") then
				local number = value:match("#(.+)")
				value = tonumber(number)
            end
			config[prev_key][key] = value
		elseif #line ~= 0 then
			print("unknown line in config file: '".. line.."'")
        end
    end
    return config
end