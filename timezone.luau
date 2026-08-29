local timezones={
	"PST" = 3
}



function onActivate(id)
	local timezone = id:match("(PST)")
	if timezone then
	    launcher.setResult(id,timezones[timezone])

	end
	
end
