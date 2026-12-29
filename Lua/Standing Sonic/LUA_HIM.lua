local PS = PicoSonics
local PITHEALTH_MAX = 4

states[S_STANDINGDIEBOOM] = {
	sprite = SPR_BARX,
	frame = 0|FF_FULLBRIGHT|FF_ANIMATE,
	tics = 8, // 3 (var1) * 4 (var2)
	var1 = 3,
	var2 = 2,
	nextstate = S_NULL,
}

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin != "standingsonic" return end
	
	player.standingpithealth = PITHEALTH_MAX
	player.standgroundedcount = 0
	S_StartSound(player.mo, L_Choose(sfx_litng1, sfx_litng2, sfx_litng3, sfx_litng4))
end)

addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid) return end
	if not (player.mo.skin == "standingsonic") return end
	if player.standingthokcount == nil
		player.standingthokcount = 1
	end
	
	if player.standgroundedcount == nil
		player.standgroundedcount = 0
	end
	
	if P_IsObjectOnGround(player.mo)
		player.standingthokcount = 1
		player.standgroundedcount = $ + 1
	else
		player.standgroundedcount = 0
	end
	
	if player.standingpithealth == nil
		player.standingpithealth = PITHEALTH_MAX
	end
	
	if player.stndcrushertics == nil
		player.stndcrushertics = 0
	end
	
	if player.mo.health <= 0
	or player.playerstate == PST_DEAD
		player.standingpithealth = PITHEALTH_MAX
	end
	
	if player.stndcrushertics == nil
		player.stndcrushertics = 0
	end
	
	if not (ps_matchnerfs.value
	and gametype & GTR_RINGSLINGER)
		if player.standgroundedcount >= TICRATE*2
			if player.standingpithealth < PITHEALTH_MAX
				player.standingpithealth = PITHEALTH_MAX
				S_StartSound(player.mo, sfx_stndhl)
			end
		end
	end
	
	if (player.playerstate == PST_LIVE or player.playerstate == PST_REBORN)
	or player.standingdeathfade == nil
		player.standingdeathfade = 0
		player.standingdeadz = nil
		player.standingdeathstyle = nil
	end
	
	if not (ps_matchnerfs.value
	and gametype & GTR_RINGSLINGER)
		player.powers[pw_spacetime] = spacetimetics
		player.powers[pw_underwater] = underwatertics
	end
	
	if player.stndcrushertics <= 0
		player.mo.spriteyscale = FRACUNIT
	end
	
	if player.stndcrushertics > 0
		player.pflags = $ & ~PF_SPINNING
		if player.mo.state == S_PLAY_ROLL
		or player.mo.state == S_PLAY_JUMP
			player.mo.state = S_PLAY_WALK
			player.mo.height = $/4
		end
	end
	
	if player.stndcrushertics > 0
		player.stndcrushertics = $ - 1
	end
	
	if player.playerstate == PST_DEAD
		if player.standingdeathstyle == nil
			player.standingdeathstyle =  PS.Random_Range(0, 4)
		end
		local deathstyle = player.standingdeathstyle // everything after 1 is also fade!
		// eventually new ones will be added
		if deathstyle == 2
			if player.standingdeadz == nil
				player.standingdeadz = player.mo.z
			end
			P_SetObjectMomZ(player.mo, 0)
			player.mo.momz = 0
			//P_SetOrigin(player.mo, player.mo.x, player.mo.y, player.standingdeadz)
			P_MoveOrigin(player.mo, player.mo.x, player.mo.y, player.standingdeadz)
			player.mo.alpha = 0
		elseif player.mo.momz*P_MobjFlip(player.mo) <= 0
			if player.standingdeadz == nil
				player.standingdeadz = player.mo.z
			end
			P_SetObjectMomZ(player.mo, 0)
			player.mo.momz = 0
			//P_SetOrigin(player.mo, player.mo.x, player.mo.y, player.standingdeadz)
			P_MoveOrigin(player.mo, player.mo.x, player.mo.y, player.standingdeadz)
			player.standingdeathfade = $ + 1
			if deathstyle == 0
			or deathstyle >= 3
				local fadeamount = player.standingdeathfade * 2
				local ticduration = 75
				player.mo.alpha = FRACUNIT - fadeamount*FRACUNIT/ticduration
				//player.mo.alpha = FRACUNIT - (FRACUNIT/((player.standingdeathfade * 5)*FRACUNIT))
				if player.standingdeathfade >= ticduration
					player.mo.alpha = 0
				end
				if player.mo.state ~= S_PLAY_DEAD
				and player.mo.alpha > 0
					player.mo.state = S_PLAY_DEAD
				end
				/*
				if player.standingdeathfade == 5
					player.mo.frame = $|TR_TRANS10
				elseif player.standingdeathfade == 10
					player.mo.frame = $|TR_TRANS20
				elseif player.standingdeathfade == 15
					player.mo.frame = $|TR_TRANS30
				elseif player.standingdeathfade == 20
					player.mo.frame = $|TR_TRANS40
				elseif player.standingdeathfade == 25
					player.mo.frame = $|TR_TRANS50
				elseif player.standingdeathfade == 30
					player.mo.frame = $|TR_TRANS60
				elseif player.standingdeathfade == 35
					player.mo.frame = $|TR_TRANS70
				elseif player.standingdeathfade == 40
					player.mo.frame = $|TR_TRANS80
				elseif player.standingdeathfade == 45
					player.mo.frame = $|TR_TRANS90
				elseif player.standingdeathfade == 50
					player.mo.sprite = SPR_NULL
					player.mo.frame = A
				end
				*/
			elseif deathstyle == 1
				if player.standingdeathfade == (3*TICRATE)/2
					local boom = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_EXPLODE)
					if boom and boom.valid
						boom.state = S_STANDINGDIEBOOM
						boom.scale = FRACUNIT*2
						S_StartSound(nil, sfx_s3k4e)
						P_StartQuake(32*FRACUNIT, 15)
					end
					player.mo.alpha = 0
				end
			end
		end
	end
/*
	if (player.powers[pw_super] < 1 and not (player.solchar and player.solchar.istransformed)) return end
	if player.mo.state == S_PLAY_SUPER_TRANS1
	or player.mo.state == S_PLAY_SUPER_TRANS2
	or player.mo.state == S_PLAY_SUPER_TRANS3
	or player.mo.state == S_PLAY_SUPER_TRANS4
	or player.mo.state == S_PLAY_SUPER_TRANS5
	or player.mo.state == S_PLAY_SUPER_TRANS6
	return end

	if player.superflymom == nil
		player.superflymom = 0
	end
	local vmove = 0
	if player.cmd.buttons & BT_JUMP
	and not (player.cmd.buttons & BT_SPIN)
		vmove = 1
	end
	if player.cmd.buttons & BT_SPIN
	and not (player.cmd.buttons & BT_JUMP)
		vmove = -1
	end
	
	player.superflymom = $ + 6*vmove
	player.superflymom = $*29/30
	
	P_SetObjectMomZ(player.mo, player.superflymom*FRACUNIT)
	*/
end)

addHook("ShouldDamage", function(target, inflictor, source, damage, damagetype)
	if not target or not target.valid or not target.player or not target.player.valid then return end
	
	local player = target.player
	local pitspeed = 35*FRACUNIT
	if target.skin != "standingsonic" then return end
	
	if ps_matchnerfs.value
	and gametype & GTR_RINGSLINGER
		return
	end
	
	if (damagetype == DMG_DEATHPIT) then
		if player.standingpithealth >= 1
		or player.powers[pw_super] >= 1
			if player.powers[pw_super] >= 1
				pitspeed = 55*FRACUNIT
			else
				if player.standingpithealth == 1
					pitspeed = 40*FRACUNIT
				elseif player.standingpithealth == 2
					pitspeed = 35*FRACUNIT
				elseif player.standingpithealth >= 3
					pitspeed = 30*FRACUNIT
				end
			end
			P_SetObjectMomZ(target, pitspeed)
			S_StartSound(target, sfx_bshit)
			if player.powers[pw_super] == 0
				player.standingpithealth = $ - 1
			end
			return false
		else
			return
		end
	elseif damagetype == DMG_CRUSHED
		player.mo.state = S_PLAY_STND
		player.pflags = $ & ~PF_SPINNING
		if player.stndcrushertics <= 0
			S_StartSound(player.mo, sfx_pcsplt)
		end
		player.stndcrushertics = 4*TICRATE
		player.mo.spriteyscale = FRACUNIT/4
		player.mo.height = $/4 // stupid simple and probably returns to normal if you do anything but whatever
		return false
	elseif damagetype == DMG_INSTAKILL
	or damagetype == DMG_SPECTATOR
	or damagetype & DMG_DEATHMASK
		return
	end
	if (player.powers[pw_shield] ~= SH_NONE) then return end
	if (player.rings > 0) then return end
	if P_PlayerInPain(player) then return false end
	if player.powers[pw_flashing] then return false end
	if player.powers[pw_super] or (player.solchar and player.solchar.istransformed) then return false end
	P_DoPlayerPain(player, source, inflictor)
	P_PlayerEmeraldBurst(player)
	P_PlayerRingBurst(player)
	P_PlayerWeaponPanelOrAmmoBurst(player)
	P_PlayerFlagBurst(player)
	player.rings = 0
	
	//S_StartSound(target, (damagetype == DMG_SPIKE) and sfx_spkdth or sfx_shldls)
	S_StartSound(target, sfx_bshit)
	return false
end, MT_PLAYER)

addHook("SpinSpecial", function(player)
	if player.mo.skin != "standingsonic"
		return 
	end
	
	if player.stndcrushertics > 0
		return true
	end
end)

addHook("AbilitySpecial", function(player)
	if player.mo.skin != "standingsonic"
		return 
	end
	if player.pflags&PF_THOKKED
		return true
	end
	local actionspd = FixedMul(player.mo.scale, player.actionspd)
	local jumpfactor = (39*FRACUNIT)/4
	if player.powers[pw_super] >= 1
		jumpfactor = $*5/2
	end
	if (player.solchar and player.solchar.istransformed)
		jumpfactor = $*3/2
	end
	if player.mo.eflags & MFE_UNDERWATER
		actionspd = $/2
		jumpfactor = FixedMul($, FixedDiv(117, 200))
	end
	if player.standingthokcount <= 1
		S_StartSound(player.mo, sfx_s3k4b)
		P_SetObjectMomZ(player.mo, jumpfactor)
		player.standingthokcount = $ + 1
		player.mo.state = S_PLAY_SPRING
	else
		P_InstaThrust(player.mo, player.mo.angle, actionspd)
		P_SpawnThokMobj(player)
		S_StartSound(player.mo, sfx_thok)
		player.mo.state = S_PLAY_JUMP
		if player.powers[pw_super] >= 1
			player.standingthokcount = 1
		elseif (player.solchar and player.solchar.istransformed)
			player.standingthokcount = 0
		else
			player.pflags = $|PF_THOKKED
		end
	end
	return true
end)

addHook("PlayerThink", function(player)

	-- If the player JUST became super:
	if player.powers[pw_super] == 1
	and player.mo.skin == "standingsonic" then
		-- Change the music to lump MUSIC, and set it as looping
		-- (Only do it for the current player)
		S_ChangeMusic("STDSUP", true, player)
		//P_PlayJingleMusic(player, "BONKNI", 0, true, JT_SUPER)
	end
end)

addHook("PlayerHeight", function(player)
	if player.mo.skin == "standingsonic" //not (player.mo.eflags & MFE_VERTICALFLIP)
	//and player.mo.skin == "standingsonic"
		if player.stndcrushertics ~= nil
		and player.stndcrushertics > 0
			return P_GetPlayerSpinHeight(player) / 2
		elseif P_PlayerShouldUseSpinHeight(player)
			return P_GetPlayerSpinHeight(player)
		else
			return P_GetPlayerHeight(player)
		end
	end
end)

addHook("PlayerCanEnterSpinGaps", function(player)
	if (player and player.valid and player.mo and player.mo.valid)
		local mo = player.mo
		if mo.skin == "standingsonic"
			if player.stndcrushertics > 0
				//if not (mo.eflags & MFE_VERTICALFLIP)
					mo.height = P_GetPlayerSpinHeight(player) / 2
				//end
				player.pflags = $ & ~(PF_SPINNING)
				//if (not (leveltime & 15))
				//	S_StartSound(player.mo, sfx_mindig)
				//end
				return true
			end
		end
	end
end)

local function DoorCollideAndStuff(yesmobj, nomobj)
	if not (yesmobj and yesmobj.valid and yesmobj.player and yesmobj.player.valid and yesmobj.skin == "standingsonic" and nomobj and nomobj.valid)
		// if we don't: exist, are a player, are standing sonic, and our collider doesn't exist, kill the script boy!
		return
	end
	
	if nomobj.z + nomobj.height < yesmobj.z or yesmobj.z + yesmobj.height < nomobj.z then return end
	// good, now our script should work peachy

	if (nomobj.type == MT_SALOONDOOR or nomobj.type == MT_SALOONDOORCENTER)
		if nomobj.health
		and not (nomobj.flags & MF_NOCLIP)
		and not (yesmobj.player.powers[pw_carry] == CR_MINECART)
			if PS.Random_Range(0, 100) < 3
				S_StartSound(yesmobj, sfx_jnpop)
			else
				S_StartSound(yesmobj, sfx_wbreak)
				for d = 0,12 do
					local debris = P_SpawnMobjFromMobj(nomobj, PS.Random_Range(-50,50)*nomobj.scale, PS.Random_Range(-50,50)*nomobj.scale, PS.Random_Range(5,80)*nomobj.scale, MT_WOODDEBRIS)
					if debris and debris.valid
						debris.flags = $|MF_BOUNCE|MF_GRENADEBOUNCE|MF_NOCLIPTHING
						P_InstaThrust(debris, yesmobj.angle+(PS.Random_Range(-20,20)*ANG1), yesmobj.player.speed+8*yesmobj.scale)
						P_SetObjectMomZ(debris, PS.Random_Range(-4,8)*yesmobj.scale, false)
					end
				end
				nomobj.flags = $|MF_NOCLIP
				if nomobj.type == MT_SALOONDOOR
					P_KillMobj(nomobj, yesmobj, yesmobj)
				end
			end
		end
	end
end

addHook("MobjCollide", DoorCollideAndStuff, MT_PLAYER)
addHook("MobjMoveCollide", DoorCollideAndStuff, MT_PLAYER)


