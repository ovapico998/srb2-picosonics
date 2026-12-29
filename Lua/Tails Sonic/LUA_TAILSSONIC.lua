local PS = PicoSonics

local function StartModFly(player)
	if not player and player.mo and player.valid return end
	if player.mo.skin != "tailssonic" return end

	player.tailsgroundpounding = 0
	if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND
	and not (ps_matchnerfs.value and gametyperules & GTR_RINGSLINGER)
		P_SetObjectMomZ(player.mo, ((39*FRACUNIT)/4)*9/4)
		S_StartSound(player.mo, sfx_wdjump)
	else
		P_SetObjectMomZ(player.mo, ((39*FRACUNIT)/4)*3/2)
		if player.powers[pw_shield] & SH_NOSTACK == SH_WHIRLWIND
			S_StartSound(player.mo, sfx_wdjump) // mandela effect with ps_matchnerfs
		end
	end
	player.pflags = $ & ~(PF_JUMPED|PF_NOJUMPDAMAGE|PF_SPINNING|PF_STARTDASH)
	player.pflags = $|PF_THOKKED
	player.powers[pw_strong] = $|STR_FLY
	player.mo.state = S_PLAY_FLY
	player.tailsgroundpoundspeed = 0
	S_StartSound(player.mo, sfx_s3k77)
	player.powers[pw_tailsfly] = tailsflytics + 1
	player.igroundpoundedastails = 1
	
end

addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin != "tailssonic" return end
	
	if player.playerstate ~= PST_LIVE
	or player.mo.state == S_PLAY_DEAD
		player.tailsgroundpounding = 0
		player.tailsgroundpoundspeed = 0
		player.igroundpoundedastails = 0
		return
	end
	
	if player.powers[pw_carry] == CR_NIGHTSMODE
		player.tailsgroundpounding = 0
		player.tailsgroundpoundspeed = 0
		player.igroundpoundedastails = 0
		return
	end
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	if player.mo.state == S_PLAY_FLY_TIRED
		if player.mo.momz < -12*player.mo.scale
			P_SetObjectMomZ(player.mo, -12*FRACUNIT)
		end
	end
	if player.tailsgroundpounding == nil
		player.tailsgroundpounding = 0
	end
	if player.tailsgroundpoundspeed == nil
		player.tailsgroundpoundspeed = 0
	end
	if player.igroundpoundedastails == nil
		player.igroundpoundedastails = 0
	end
	
	if player.playerstate == PST_DEAD
	or player.mo.health <= 0
	or player.mo.state == S_PLAY_DEAD
	or player.mo.state == S_PLAY_DRWN
		player.tailsgroundpounding = 0
		player.tailsgroundpoundspeed = 0
		player.igroundpoundedastails = 0
	end
	
	if P_IsObjectOnGround(player.mo)
	and player.tailsgroundpounding == 0
		player.igroundpoundedastails = 0
	end
	
	local mymaxspeed = 60*player.mo.scale
	if player.powers[pw_super]
	or player.powers[pw_sneakers]
		mymaxspeed = 80*player.mo.scale
	end
	
	if ps_matchnerfs.value
	and gametyperules & GTR_RINGSLINGER
		if player.powers[pw_super]
		or player.powers[pw_sneakers]
			mymaxspeed = 60*player.mo.scale
		else
			mymaxspeed = 40*player.mo.scale
		end
	end
	
	if (player.powers[pw_shield] & SH_NOSTACK) == SH_FLAMEAURA
		mymaxspeed = $ + (10*player.mo.scale)
	end
	
	if player.tailsgroundpounding == 1
	or player.tailsgroundpounding == 2
		local downspeed = (-40-player.tailsgroundpoundspeed)*FRACUNIT
		if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
		or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
			downspeed = (-60-player.tailsgroundpoundspeed)*FRACUNIT
		end
		if not AmIFloored
			P_SetObjectMomZ(player.mo, downspeed)	
		end
		local trail = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_THOK)
		P_MoveOrigin(trail, player.mo.x, player.mo.y, player.mo.z - 7 * player.mo.scale)
		trail.fuse = 13
		trail.frame = TR_TRANS60|A
		trail.imatails = 1
		trail.color = player.mo.color
		if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
		or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
			player.tailsgroundpoundspeed = $ + 2
		else
			player.tailsgroundpoundspeed = $ + 1
		end
		if player.tailsgroundpoundspeed >= 70
			if ps_matchnerfs.value
			and gametyperules & GTR_RINGSLINGER
				player.tailsgroundpoundspeed = 10
			else
				player.tailsgroundpoundspeed = 70
			end
		end
		if (AmIFloored or player.powers[pw_justsprung])
		and player.playerstate == PST_LIVE
		and player.mo.health > 0
			if player.tailsgroundpounding == 2
			and not player.powers[pw_justsprung]
				if P_IsObjectInGoop(player.mo)
					for i = 0, 31 do
						local angle = i * ANGLE_22h
						local distance = 15 * player.mo.scale
						local x = player.mo.x + FixedMul(sin(angle), distance)
						local y = player.mo.y + FixedMul(cos(angle), distance)
						local z = player.mo.z

						local explode = P_SpawnMobj(x, y, z, MT_DUST)
						explode.momx = FixedMul(sin(angle), distance)
						explode.momy = FixedMul(cos(angle), distance)
						explode.scale = player.mo.scale
					end
					S_StartSound(player.mo, sfx_s3k77)
					player.mo.state = S_PLAY_SPRING
					P_SetObjectMomZ(player.mo, (39*FRACUNIT)/4)
					player.tailsgroundpounding = 0
					player.tailsgroundpoundspeed = 0
					if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
						P_ElementalFire(player, true)
					end
				else
					P_InstaThrust(player.mo, player.mo.angle, min(mymaxspeed,40*player.mo.scale+player.speed))
					player.mo.state = S_PLAY_ROLL
					player.pflags = $|PF_SPINNING|PF_SPINDOWN
					player.tailsgroundpounding = 0
					player.tailsgroundpoundspeed = 0
				end
			else
				if AmIFloored
					for i = 0, 31 do
						local angle = i * ANGLE_22h
						local distance = 15 * player.mo.scale
						local x = player.mo.x + FixedMul(sin(angle), distance)
						local y = player.mo.y + FixedMul(cos(angle), distance)
						local z = player.mo.z

						local explode = P_SpawnMobj(x, y, z, MT_DUST)
						explode.momx = FixedMul(sin(angle), distance)
						explode.momy = FixedMul(cos(angle), distance)
						explode.scale = player.mo.scale
					end
				end
				if not player.powers[pw_justsprung]
					StartModFly(player)
				else
					player.pflags = $ & ~PF_SPINNING
					player.tailsgroundpounding = 0
					player.tailsgroundpoundspeed = 0
					player.mo.state = S_PLAY_SPRING
				end
			end
		end
	end
	
	if player.tailsgroundpounding
		player.powers[pw_strong] = $|STR_SPRING
	elseif player.powers[pw_strong] & STR_SPRING
		player.powers[pw_strong] = $ & ~STR_SPRING
	end
	
	if player.igroundpoundedastails
		if (leveltime % 10 == 0)
		//and not (player.mo.eflags & MFE_UNDERWATER)
		and not player.spectator
			if player.mo.state == S_PLAY_FLY
				S_StartSound(player.mo, sfx_putput)
				//S_StartSound(player.mo, sfx_s3kba)
			elseif player.mo.state == S_PLAY_FLY_TIRED
				S_StartSound(player.mo, sfx_pudpud)
				//S_StartSound(player.mo, sfx_s3kbb)
			elseif player.mo.state == S_PLAY_SWIM
				S_StartSound(player.mo, sfx_s3k7d)
			end
		end
	elseif (leveltime % 10 == 0)
	and not player.spectator
		if player.mo.state == S_PLAY_SWIM
			S_StartSound(player.mo, sfx_s3k7d)
		end
	end

	if player.playerstate == PST_DEAD
	or player.mo.health <= 0
	or player.mo.state == S_PLAY_DEAD
	or player.mo.state == S_PLAY_DRWN
		player.tailsgroundpounding = 0
		player.tailsgroundpoundspeed = 0
		player.igroundpoundedastails = 0
	end
	
	if player.mo.eflags & MFE_UNDERWATER
		if player.mo.state == S_PLAY_SWIM
			player.powers[pw_tailsfly] = tailsflytics + 1 // infinite water flight
		end
	end
end)

addHook("AbilitySpecial", function(player)
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin != "tailssonic" return end
	if player.tailsgroundpounding return true end
	
	local mymaxspeed = 80*player.mo.scale
	if player.powers[pw_super]
	or player.powers[pw_sneakers]
		mymaxspeed = 120*player.mo.scale
	end
	
	if ps_matchnerfs.value
	and gametyperules & GTR_RINGSLINGER
		if player.powers[pw_super]
		or player.powers[pw_sneakers]
			mymaxspeed = 80*player.mo.scale
		else
			mymaxspeed = 60*player.mo.scale
		end
	end
	
	if player.mo.state ~= S_PLAY_FLY and player.mo.state ~= S_PLAY_FLY_TIRED
	and player.mo.state ~= S_PLAY_SWIM
		if player.cmd.buttons & BT_CUSTOM1
		or player.cmd.buttons & BT_SPIN
			if player.cmd.buttons & BT_SPIN
				P_InstaThrust(player.mo, player.mo.angle, min(mymaxspeed,40*player.mo.scale+player.speed))
			else
				P_InstaThrust(player.mo, player.mo.angle, 40*player.mo.scale+player.speed)
			end
			P_SpawnThokMobj(player)
			S_StartSound(player.mo, sfx_thok)
			if player.cmd.buttons & BT_SPIN
				player.tailsgroundpounding = 2
			else
				player.tailsgroundpounding = 1
			end
			P_SetObjectMomZ(player.mo, -20*FRACUNIT)
			return true
		end
	elseif player.pflags & PF_THOKKED
	and player.powers[pw_tailsfly]
	and player.igroundpoundedastails
		if player.igroundpoundedastails
			if player.powers[pw_super] >= 1
				player.fly1 = 30
				/*
				if player.speed < 20*player.mo.scale
					P_Thrust(player.mo, R_PointToAngle2(0,0,player.mo.momx,player.mo.momy), 4*player.mo.scale)
				end
				*/
			else
				player.fly1 = 20
			end
			return true
		end
	end
end)

addHook("MobjDamage", function(mo, infl, src, dmg)
	if not (mo and mo.valid) return end
	if not (infl and infl.valid and infl.player) return end
	if not (src and src.valid) return end
	if mo.flags | MF_ENEMY
	or mo.flags | MF_MONITOR
	or mo.flags | MF_BOSS
		if infl.skin == "tailssonic"
		and (infl.state == S_PLAY_ROLL or infl.state == S_PLAY_JUMP)
		and infl.player.tailsgroundpounding
			for i = 0, 31 do
				local angle = i * ANGLE_22h
				local distance = 15 * infl.scale
				local x = infl.x + FixedMul(sin(angle), distance)
				local y = infl.y + FixedMul(cos(angle), distance)
				local z = infl.z

				local explode = P_SpawnMobj(x, y, z, MT_DUST)
				explode.momx = FixedMul(sin(angle), distance)
				explode.momy = FixedMul(cos(angle), distance)
				explode.scale = infl.scale
			end
			StartModFly(infl.player)
		end
	end
end)

addHook("MobjDeath", function(mo, infl, src, dmg)
	if not (mo and mo.valid) return end
	if not (infl and infl.valid and infl.player) return end
	if not (src and src.valid) return end
	if mo.flags | MF_MONITOR
		if infl.skin == "tailssonic"
		and (infl.state == S_PLAY_ROLL or infl.state == S_PLAY_JUMP)
		and infl.player.tailsgroundpounding
			for i = 0, 31 do
				local angle = i * ANGLE_22h
				local distance = 15 * infl.scale
				local x = infl.x + FixedMul(sin(angle), distance)
				local y = infl.y + FixedMul(cos(angle), distance)
				local z = infl.z

				local explode = P_SpawnMobj(x, y, z, MT_DUST)
				explode.momx = FixedMul(sin(angle), distance)
				explode.momy = FixedMul(cos(angle), distance)
				explode.scale = infl.scale
			end
			StartModFly(infl.player)
		end
	end
end)

addHook("ShieldSpecial", function(player)
	if player and player.valid
	and player.mo and player.mo.valid
	and player.mo.skin == "tailssonic"
		local mymaxspeed = 60*player.mo.scale
		if player.powers[pw_super]
		or player.powers[pw_sneakers]
			mymaxspeed = 80*player.mo.scale
		end
		
		if ps_matchnerfs.value
		and gametyperules & GTR_RINGSLINGER
			if player.powers[pw_super]
			or player.powers[pw_sneakers]
				mymaxspeed = 60*player.mo.scale
			else
				mymaxspeed = 40*player.mo.scale
			end
		end

		if (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
			return true
		end

		if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
		or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
			return true
		end

		if (player.powers[pw_shield] & SH_NOSTACK) == SH_FLAMEAURA
			if player.cmd.buttons & BT_JUMP
				P_InstaThrust(player.mo, player.mo.angle, min(mymaxspeed,40*player.mo.scale+player.speed))
				P_SpawnThokMobj(player)
				S_StartSound(player.mo, sfx_thok)
				S_StartSound(player.mo, sfx_s3k43)
				player.tailsgroundpounding = 2
				P_SetObjectMomZ(player.mo, -20*FRACUNIT)
				//player.pflags = $|PF_THOKKED
				player.pflags = $|PF_SHIELDABILITY
			end
		end
	end
end)





