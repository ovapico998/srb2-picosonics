local PS = PicoSonics
local DSS = PS.DaStupidInfo

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	//if player.mo.skin ~= DSS.skinofchoice return end
	player.dastupidmajorversionnumber = PS.Random_Range(0, 8)
	player.dastupidminorversionnumber = PS.Random_Range(1, 11)
	player.dastupidmodname = L_Choose("AltSonics", "AltSonics 1", "AltSonics 2", "PicoSonics", "PicoSonics", "PicoSonics", "PicoSonics", "PicoSonics", "PicoSonics", "PicoSonics", "Bouncy Sonic", "Bouncy Sonic", "DaStupidSonic", "Ronic", "Ronic", "PicoMod", "SRB2: Oops, All Sonics", "SonicMod", "Not Modern Sonic")
	player.dastupidversionnumberdraw = player.dastupidmodname.." "..L_Choose("v", "v", "v", "v", "v", "v", "v", "Beta v", "Alpha v", "Omega v", "Leaked Build v", "Remaster v", "Monitored Up v", "Roboblaster Edition v", "v2.0 Port v", "v2.1 Port v", "v2.3 Port v")..tostring(player.dastupidmajorversionnumber)..L_Choose(".",".0.")..tostring(player.dastupidminorversionnumber)
	/*
	if player.mo.skin == DSS.skinofchoice
		print(player.dastupidversionnumberdraw)
	end
	*/
end)

hud.add(function(v, player, camera)
	if player and player.valid
	and player.mo and player.mo.valid
	and player.mo.skin == DSS.skinofchoice and ps_dastupidpersonalization.value
		v.drawString(hudinfo[HUD_RINGS].x, hudinfo[HUD_RINGS].y + 16, player.dastupidversionnumberdraw, V_SNAPTOLEFT|V_SNAPTOTOP|V_ALLOWLOWERCASE|V_PERPLAYER, "thin")
	end
end)