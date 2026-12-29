local PS = PicoSonics
local DSS = PS.DaStupidInfo

addHook("MusicChange", function(oldname, newname)
	if consoleplayer
		local character = skins[consoleplayer.skin].name
		local thenameiwant = string.lower(newname) // my code is only in LOWERCASE, screw capitalization!
		if character == DSS.skinofchoice
			if thenameiwant == "gfz1"
				return "DSSGF1"
			elseif thenameiwant == "gfz2"
				return "DSSGF2"
			end
		end
	end
end)



