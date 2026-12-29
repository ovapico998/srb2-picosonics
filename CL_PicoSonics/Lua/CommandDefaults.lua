// if i for some reason did not make it clear during any of the other bits of text i've written, i do NOT support icezer's actions
// fucked up shit

// function, like the commands they come from, come from icezer's altsonic with modifications
// mainly, it no longer will set a console messages UNLESS there is no dat file
// if there's a dat file, it'll set the value like most of the other picosonics instead of "console spam"
// obviously includes more than one command

// if i for some reason did not make it clear during any of the other bits of text i've written, i do NOT support icezer's actions
// fucked up shit
addHook("PlayerSpawn", function(p)
	local playsound = 0
	if io //and p == consoleplayer
		if p.legacybombmoveset == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/oldbombsonic.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on"
					//COM_BufInsertText(p, "ps_oldbombmovesets on")
					p.legacybombmoveset = true
				elseif string == "0" or string == "false" or string == "off" or string == nil
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_oldbombmovesets off")
					else
						p.legacybombmoveset = false
					end
				end
				file:close()
			end
		end
		
		if p.bouncywaittoggle == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/bouncysonicwaiting.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on" or string == nil
					//COM_BufInsertText(p, "ps_bouncywaiting on")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_bouncywaiting on")
					else
						p.bouncywaittoggle = true
					end
				elseif string == "0" or string == "false" or string == "off"
					//COM_BufInsertText(p, "ps_bouncywaiting off")
					p.bouncywaittoggle = false
				end
				file:close()
			end
		end
		
		if p.picoronicfootsteps == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/ronicfootsteps.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on" or string == nil
					//COM_BufInsertText(p, "ps_ronicfootsteps on")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_ronicfootsteps on")
					else
						p.picoronicfootsteps = true
					end
				elseif string == "0" or string == "false" or string == "off"
					//COM_BufInsertText(p, "ps_ronicfootsteps off")
					p.picoronicfootsteps = false
				end
				file:close()
			end
		end
		
		if p.picoslammymomentum == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/slammymomentum.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on"
					//COM_BufInsertText(p, "ps_slammymomentum on")
					p.picoslammymomentum = true
				elseif string == "0" or string == "false" or string == "off" or string == nil
					//COM_BufInsertText(p, "ps_slammymomentum off")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_slammymomentum off")
					else
						p.picoslammymomentum = false
					end
				end
				file:close()
			end
		end
		
		if p.visibledsshands == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/dsshands.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on" or string == nil
					//COM_BufInsertText(p, "ps_slammymomentum on")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_dsshands on")
					else
						p.visibledsshands = true
					end
				elseif string == "0" or string == "false" or string == "off"
					//COM_BufInsertText(p, "ps_slammymomentum off")
					p.visibledsshands = false
				end
				file:close()
			end
		end
		
		if p.dssboomhands == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/dssboomhands.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on"
					//COM_BufInsertText(p, "ps_slammymomentum on")
					p.dssboomhands = true
				elseif string == "0" or string == "false" or string == "off" or string == nil
					//COM_BufInsertText(p, "ps_slammymomentum off")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_dssboomhands off")
					else
						p.dssboomhands = false
					end
				end
				file:close()
			end
		end
		
		if p.dsscosmetics == nil
			playsound = 1
			local file = io.openlocal("client/picosonics/dsscosmetics.dat")
			if file
				local string = file:read("*a")
				if string == "1" or string == "true" or string == "on" or string == nil
					//COM_BufInsertText(p, "ps_slammymomentum on")
					if string == nil
					and p == consoleplayer
						COM_BufInsertText(p, "ps_dsscosmetics on")
					else
						p.dsscosmetics = true
					end
				elseif string == "0" or string == "false" or string == "off"
					//COM_BufInsertText(p, "ps_slammymomentum off")
					p.dsscosmetics = false
				end
				file:close()
			end
		end
		
		if playsound
			CONS_Printf(p, "PicoSonics configurations loaded!")
			//S_StartSound(nil, sfx_utsave, p)
		end
	end
end)

// if i for some reason did not make it clear during any of the other bits of text i've written, i do NOT support icezer's actions
// fucked up shit


