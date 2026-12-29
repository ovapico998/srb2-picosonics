local exePain = function(exe,mo)
	S_StartSound(exe,sfx_xstun)
	exe.state = S_EXEPAIN
	exe.flashing = 3*TICRATE
	
	-- Drop anyone who might be grabbed
	if exe.gotcha and mo and mo.valid and mo.player
		if player.bouncygroundpounding
			mo.player.bouncygroundpounding = 0
			mo.state = S_PLAY_SPRING
			S_StartSound(player.mo, sfx_s3kae)
		else
			P_DoPlayerPain(mo.player,exe,exe)
			S_StartSound(exe,sfx_xoops)
		end
		P_RestoreMusic(mo.player)
	end
	
	exe.gotcha = false
	exe.killplayer = nil
	exe.lastflick = nil
	exe.flickcount = 0
	exe.flags = $&~(MF_NOCLIP|MF_NOCLIPHEIGHT)
	
	if exe.stuns
		exe.stuns = $+1
		
		-- brotational force does NOT get pissed
		/*
		if not ragedone
		and dorage.value
		and (exe.stuns >= maxrage.value
		or (exe.stuns >= minrage.value
		and P_RandomChance(FU*(exe.stuns-minrage.value)/(maxrage.value-minrage.value))))
			exerage = -1
			ragedone = true
		end
		*/
	else
		exe.stuns = 1
	end
end

addHook("TouchSpecial", function(exe, mo)
	if exe
	and exe.valid
	and exe.health
	and exe.type == MT_SONICEXE
		if exe.state == S_EXELAUGH
			return true end
		if mo
		and mo.valid
		and mo.player
		and mo.player.playerstate == PST_LIVE
			local player = mo.player
			if exe.state == S_EXERUN
				if not exe.flashing
				and (
						((player.pflags & PF_SPINNING) or (player.panim == PA_DASH))
						--or ((player.pflags & PF_JUMPED) and not (player.pflags & PF_NOJUMPDAMAGE))
						or (player.powers[pw_strong] & STR_PUNCH)
						or (player.echoes and player.echoes.phanttwirl)
						or (player.bouncygroundpounding)
					)
				and not (player.pflags & PF_STARTDASH)
				and not (player.echoes and (player.echoes.voidorb or player.skipsmug)) -- Because Echoes's dance counts as PA_DASH. For some fucking reason.
				and mo.skin != "elfilin"
				--and not exerage
					exePain(exe,exe.target) -- Stun X
				elseif mo == exe.target
					if exe.melee
					or (exerage
					and not wouldDie(mo))
						exe.angle = R_PointToAngle2(exe.x,exe.y,mo.x,mo.y)
						P_DamageMobj(mo,exe,exe)
						S_StartSound(exe,sfx_xmelee)
						--S_StartSound(exe,sfx_xhit1+P_RandomKey(5))
						P_InstaThrust(exe,exe.angle,-3*FU)
						P_SetObjectMomZ(exe,12*FU,false)
						P_MoveOrigin(exe,exe.x,exe.y,exe.z+(12*FU*P_MobjFlip(exe)))
						P_SpawnMobjFromMobj(mo,0,0,0,MT_XMELEE)
						exe.scaredycat = nil
						exe.state = S_EXEFALL
						exeFindTarget(exe,false)
					else
						exe.gotcha = true -- Grab a player
						exe.parrywindow = 8
						S_StartSound(mo, sfx_s3k4a)
						
						if mo.piggybacker
							mo.piggybacker.piggybacked = nil
							mo.piggybacker = nil
							mo.onpiggy = false
							P_ResetPlayer(mo.player)
							exe.flashing = TICRATE
						end
						
						if mo.piggybacked
							mo.piggybacked.piggybacker = nil
							mo.piggybacked = nil
							P_ResetPlayer(mo.player)
							exe.flashing = TICRATE
						end
						
						if mo.player.climbing
							mo.player.climbing = 0
						end
					end
				end
			elseif exe.gotcha
			and mo != exe.target
			and not exe.flashing
			and not exerage
				exePain(exe,exe.target) -- Stun X, but this time if he's grabbing someone
			end
		end
	end
	return true
end, MT_SONICEXE)

