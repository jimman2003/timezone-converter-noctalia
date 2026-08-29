local timezones={
	"PST" = 3
}



function onActivate(id)
	local timezone = id:match("(PST)")
	if timezone
		return timezones["PST"]
	end
	
end
