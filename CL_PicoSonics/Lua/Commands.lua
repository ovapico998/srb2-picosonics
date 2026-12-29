// commands
// set here because it's used in a lot of scripts...
rawset(_G, "ps_matchnerfs", CV_RegisterVar({
	name = "ps_matchnerfs",
	defaultvalue = "On",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

rawset(_G, "ps_squishedbouncy", CV_RegisterVar({
	name = "ps_squishedbouncy",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

rawset(_G, "ps_bouncesquashandstretch", CV_RegisterVar({
	name = "ps_bouncesquashandstretch",
	defaultvalue = "On",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

// lil sonic's boss overwrite.
// basically replaces brak with big sonic for replaying with other chars
rawset(_G, "ps_bigsonicoverwrite", CV_RegisterVar({
	name = "ps_bigsonicoverwrite",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

rawset(_G, "ps_bombmultifire", CV_RegisterVar({
	name = "ps_bombmultifire",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

rawset(_G, "ps_bombmatchbombs", CV_RegisterVar({
	name = "ps_bombmatchbombs",
	defaultvalue = "On",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

rawset(_G, "ps_randompicocolors", CV_RegisterVar({
	name = "ps_randompicocolors",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))
// used for the darkcord archipelago s5 ep1 run

rawset(_G, "ps_dastupidpersonalization", CV_RegisterVar({
	name = "ps_dastupidpersonalization",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))

// plans are i add a shotgun that behaves like doom...
// it would have it's sprites, it would replace the hand too
// admin command for lols and such
// super or normal? prob normal
/*
rawset(_G, "ps_dsshotgun", CV_RegisterVar({
	name = "ps_dsshotgun",
	defaultvalue = "Off",
    flags = CV_NETVAR|CV_CHEAT,
	PossibleValue = CV_OnOff
}))
*/

// WELCOME TO ALTSONIC ZONE!
// as far as i remember, all of these commands' code is taken from the altsonic mod by icezer
// of which i do not support the actions of if not clear enough by the code
// fucked up shit

// command for bomb sonic's old moveset toggle
COM_AddCommand("ps_oldbombmovesets", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/oldbombsonic.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.legacybombmoveset = true
			CONS_Printf(player, "Bomb Sonic now uses the Spin Button only.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/oldbombsonic.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.legacybombmoveset = false
			CONS_Printf(player, "Bomb Sonic now uses a dynamic moveset.")
		else
			if arg != nil
				CONS_Printf(player, "Invalid response.")
				if PicoSonics.legacysupport
					S_StartSound(infl, sfx_20omno, player)
				else
					S_StartSound(infl, sfx_omno, player)
				end
			end
			if player.legacybombmoveset
				CONS_Printf(player, "ps_oldbombmovesets [on/off] - Switches Bomb Sonic's moveset. Currently uses Spin Only.")
			else
				CONS_Printf(player, "ps_oldbombmovesets [on/off] - Switches Bomb Sonic's moveset. Currently Dynamic.")
			end
		end
	elseif player.legacybombmoveset
		CONS_Printf(player, "ps_oldbombmovesets [on/off] - Switches Bomb Sonic's moveset. Currently uses Spin Only.")
	else
		CONS_Printf(player, "ps_oldbombmovesets [on/off] - Switches Bomb Sonic's moveset. Currently Dynamic.")
	end
end, COM_LOCAL)

// enable/disable waiting
COM_AddCommand("ps_bouncywaiting", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/bouncysonicwaiting.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.bouncywaittoggle = true
			CONS_Printf(player, "Bouncy Sonic can now stop bouncing by sitting still.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/bouncysonicwaiting.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.bouncywaittoggle = false
			CONS_Printf(player, "Bouncy Sonic can now only stop bouncing by holding Custom 1.")
		else
			if player.bouncywaittoggle
				CONS_Printf(player, "ps_bouncywaiting [on/off] - Allows Bouncy Sonic to stop bouncing by not moving. Currently enabled.")
			else
				CONS_Printf(player, "ps_bouncywaiting [on/off] - Allows Bouncy Sonic to stop bouncing by not moving. Currently disabled.")
			end
		end
	elseif player.bouncywaittoggle
		CONS_Printf(player, "ps_bouncywaiting [on/off] - Allows Bouncy Sonic to stop bouncing by not moving. Currently enabled.")
	else
		CONS_Printf(player, "ps_bouncywaiting [on/off] - Allows Bouncy Sonic to stop bouncing by not moving. Currently disabled.")
	end
end, COM_LOCAL)

// enable/disable ronic's footstep noises
COM_AddCommand("ps_ronicfootsteps", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/ronicfootsteps.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.picoronicfootsteps = true
			CONS_Printf(player, "Ronic now plays footstep sounds.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/ronicfootsteps.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.picoronicfootsteps = false
			CONS_Printf(player, "Ronic no longer plays footstep sounds.")
		else
			if player.picoronicfootsteps
				CONS_Printf(player, "ps_ronicfootsteps [on/off] - Toggles Ronic's custom footstep sounds. Currently enabled.")
			else
				CONS_Printf(player, "ps_ronicfootsteps [on/off] - Toggles Ronic's custom footstep sounds. Currently disabled.")
			end
		end
	elseif player.picoronicfootsteps
		CONS_Printf(player, "ps_ronicfootsteps [on/off] - Toggles Ronic's custom footstep sounds. Currently enabled.")
	else
		CONS_Printf(player, "ps_ronicfootsteps [on/off] - Toggles Ronic's custom footstep sounds. Currently disabled.")
	end
end, COM_LOCAL)

COM_AddCommand("ps_slammymomentum", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/slammymomentum.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.picoslammymomentum = true
			CONS_Printf(player, "Slammy T. now has momentum.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/slammymomentum.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.picoslammymomentum = false
			CONS_Printf(player, "Slammy T. no longer has momentum.")
		else
			if player.picoslammymomentum
				CONS_Printf(player, "ps_slammymomentum [on/off] - Toggles Slammy T.'s custom momentum. Currently enabled.")
			else
				CONS_Printf(player, "ps_slammymomentum [on/off] - Toggles Slammy T.'s custom momentum. Currently disabled.")
			end
		end
	elseif player.picoslammymomentum
		CONS_Printf(player, "ps_slammymomentum [on/off] - Toggles Slammy T.'s custom momentum. Currently enabled.")
	else
		CONS_Printf(player, "ps_slammymomentum [on/off] - Toggles Slammy T.'s custom momentum. Currently disabled.")
	end
end, COM_LOCAL)
// from altsonic... fearful emoji

// dsscraft command
COM_AddCommand("ps_dsshands", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dsshands.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.visibledsshands = true
			CONS_Printf(player, "DaStupidSonic now has a visible hand.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dsshands.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.visibledsshands = false
			CONS_Printf(player, "DaStupidSonic no longer has a visible hand.")
		else
			if arg != nil
				CONS_Printf(player, "Invalid response.")
				if PicoSonics.legacysupport
					S_StartSound(infl, sfx_20omno, player)
				else
					S_StartSound(infl, sfx_omno, player)
				end
			end
			if player.visibledsshands
				CONS_Printf(player, "ps_dsshands [on/off] - Determines visibility for DaStupidSonic's hands. Currently visible.")
			else
				CONS_Printf(player, "ps_dsshands [on/off] - Determines visibility for DaStupidSonic's hands. Currently invisible.")
			end
		end
	elseif player.visibledsshands
		CONS_Printf(player, "ps_dsshands [on/off] - Determines visibility for DaStupidSonic's hands. Currently visible.")
	else
		CONS_Printf(player, "ps_dsshands [on/off] - Determines visibility for DaStupidSonic's hands. Currently invisible.")
	end
end, COM_LOCAL)

// dsscraft boom hands command
COM_AddCommand("ps_dssboomhands", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dssboomhands.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.dssboomhands = true
			CONS_Printf(player, "DaStupidSonic now has Boom-styled hands.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dssboomhands.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.dssboomhands = false
			CONS_Printf(player, "DaStupidSonic now has classic styled hands.")
		else
			if arg != nil
				CONS_Printf(player, "Invalid response.")
				if PicoSonics.legacysupport
					S_StartSound(infl, sfx_20omno, player)
				else
					S_StartSound(infl, sfx_omno, player)
				end
			end
			if player.dssboomhands
				CONS_Printf(player, "ps_dssboomhands [on/off] - Determines what DaStupidSonic's hands look like if visible. Currently Sonic Boom styled.")
			else
				CONS_Printf(player, "ps_dssboomhands [on/off] - Determines what DaStupidSonic's hands look like if visible. Currently classic styled.")
			end
		end
	elseif player.dssboomhands
		CONS_Printf(player, "ps_dssboomhands [on/off] - Determines what DaStupidSonic's hands look like if visible. Currently Sonic Boom styled.")
	else
		CONS_Printf(player, "ps_dssboomhands [on/off] - Determines what DaStupidSonic's hands look like if visible. Currently classic styled.")
	end
end, COM_LOCAL)

// dss cosmetics
COM_AddCommand("ps_dsscosmetics", function(player, arg)
	if arg
		if arg == "1" or arg == "true" or arg == "on"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dsscosmetics.dat", "w+")
				file:write(arg)
				file:close()
			end
			player.dsscosmetics = true
			CONS_Printf(player, "DaStupidSonic now will use cosmetics.")
		elseif arg == "0" or arg == "false" or arg == "off"
			if io and player == consoleplayer
				local file = io.openlocal("client/picosonics/dsscosmetics.dat", "w+")
				file:write(arg)
				file:close()
			end	
			player.dsscosmetics = false
			CONS_Printf(player, "DaStupidSonic no longer uses cosmetics.")
		else
			if arg != nil
				CONS_Printf(player, "Invalid response.")
				if PicoSonics.legacysupport
					S_StartSound(infl, sfx_20omno, player)
				else
					S_StartSound(infl, sfx_omno, player)
				end
			end
			if player.dsscosmetics
				CONS_Printf(player, "ps_dsscosmetics [on/off] - Enables special cosmetics when using custom player colors as DaStupidSonic. Currently enabled.")
			else
				CONS_Printf(player, "ps_dsscosmetics [on/off] - Enables special cosmetics when using custom player colors as DaStupidSonic. Currently disabled.")
			end
		end
	elseif player.dsscosmetics
		CONS_Printf(player, "ps_dsscosmetics [on/off] - Enables special cosmetics when using custom player colors as DaStupidSonic. Currently enabled.")
	else
		CONS_Printf(player, "ps_dsscosmetics [on/off] - Enables special cosmetics when using custom player colors as DaStupidSonic. Currently disabled.")
	end
end, COM_LOCAL)

COM_AddCommand("ps_debugvars", function(player, arg)
	CONS_Printf(player, "Printing debug variables...")
	CONS_Printf(player, "Bouncy Waiting Toggle - "..tostring(player.bouncywaittoggle))
	CONS_Printf(player, "DaStupidSonic visible hands - "..tostring(player.visibledsshands))
	CONS_Printf(player, "DaStupidSonic boom hands - "..tostring(player.dssboomhands))
	CONS_Printf(player, "DaStupidSonic cosmetics hands - "..tostring(player.dsscosmetics))
end, COM_ADMIN)

/*
COM_AddCommand("ps_help", function(player, arg)
end)
*/