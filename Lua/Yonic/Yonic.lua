local PS = PicoSonics

local function P_SpawnYonicSkidDust(player, radius, sound) -- source code conversion; i assume i'm (EeveeEuphoria) the one that did this since i didn't credit anyone lol. sorry if i stole this from you
    local particle = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_SPINDUST)
    local xn = P_RandomChance(FRACUNIT/2)
    local yn = P_RandomChance(FRACUNIT/2)
    if xn then xn = -1 else xn = 1 end
    if yn then yn = -1 else yn = 1 end

    local x = particle.x + (xn * (FixedMul(radius,P_RandomFixed()) << FRACBITS))
    local y = particle.y + (yn * (FixedMul(radius,P_RandomFixed()) << FRACBITS))
    local z = particle.z --+ (PS.Random_Range(0, FRACUNIT-1))
    P_MoveOrigin(particle, x, y, z)
    particle.tics = 10
    particle.scale = (2*player.mo.scale)/3
    particle.momx = player.mo.momx/4
    particle.momy = player.mo.momy/4
    P_SetScale(particle, particle.destscale)
    P_SetObjectMomZ(particle, FRACUNIT, false)
    if player.powers[pw_super] then
        P_SetObjectMomZ(particle, FRACUNIT*3, false)
    end

    if player.mo.eflags & (MFE_UNDERWATER|MFE_TOUCHWATER) then -- smoke looks weird underwater
        particle.state = S_SPLISH1
    end

    if sound then
        S_StartSound(player.mo, sfx_s3k7e)
    end
    return particle -- the one thing the original version of this didn't do, smh smh
end

local function BouncyNilChecks(player)
	if player.bouncelandtimer == nil
		player.bouncelandtimer = 0
	end
	if player.bouncethokcount == nil
		player.bouncethokcount = 0
	end
	if player.bouncespinbouncecount == nil
		player.bouncespinbouncecount = 0
	end
	if player.bounceringcooldown == nil
		player.bounceringcooldown = 2*TICRATE
	end
	if player.bounceheight == nil
		player.bounceheight = 0
	end
	if player.bouncygroundpounding == nil
		player.bouncygroundpounding = false
	end
	if player.bouncematchnerfs == nil
		player.bouncematchnerfs = 1
	end
	if player.bouncewaittimer == nil
		player.bouncewaittimer = 0
	end
	if player.bouncyimwaiting == nil
		player.bouncyimwaiting = 0
	end
	if player.bouncywaitset == nil
		player.bouncywaitset = 0
	end
	if player.bouncesquished == nil
		player.bouncesquished = 0
	end
	if player.bouncypseudosuper == nil
		player.bouncypseudosuper = 0
	end
	if player.bouncyextraxscale == nil
		player.bouncyextraxscale = 0
	end
	if player.bouncyextrayscale == nil
		player.bouncyextrayscale = 0
	end
end

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if not (player.mo.skin == "picoyonic") return end
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	if player.picoyoniclastframe == nil
		player.picoyoniclastframe = 0
	end
	
	if player.custom1buffer == nil
		player.custom1buffer = 0
	end
	
	if player.becomebouncysonic == nil
		player.becomebouncysonic = 0
	end
	
	if player.yonicdoublejumped == nil
		player.yonicdoublejumped = 0
	end
	
	BouncyNilChecks(player)
	
	player.bouncematchnerfs = ps_matchnerfs.value
	
	local DoMatchNerfs = player.bouncematchnerfs and gametyperules & GTR_RINGSLINGER

	local imonwater = player.mo.eflags & MFE_TOUCHWATER
	local imrunningonwater = player.mo.eflags & MFE_TOUCHWATER and player.panim == PA_RUN and P_IsObjectOnGround(player.mo)
	local mysfx = sfx_prstpn
	
	if P_IsObjectOnGround(player.mo)
		if (player.speed > player.runspeed) and player.mo.state == S_PLAY_RUN and not imonwater then
			local part = P_SpawnYonicSkidDust(player, player.mo.radius/FRACUNIT, false)
			part.destscale = (player.mo.scale/4)+(player.mo.scale/2)
			part.scalespeed = FRACUNIT/19
		end
		
		if imonwater
		or player.mo.eflags & MFE_UNDERWATER
			mysfx = sfx_prstpw
		end
		
		if player.mo.frame ~= player.picoyoniclastframe
		and not imrunningonwater
		and player.picoronicfootsteps
			if player.panim == PA_WALK
				if (player.mo.frame == 3 or player.mo.frame == 7)
					S_StartSound(player.mo, mysfx)
				end
			elseif player.panim == PA_RUN
				if (player.mo.frame == 0 or player.mo.frame == 2)
					S_StartSound(player.mo, mysfx)
				end
			end
		end
	end
	
	if player.cmd.buttons & BT_CUSTOM2
		if DoMatchNerfs
		and player.custom1buffer % TICRATE == 0
		and player.custom1buffer <= (8/2)*TICRATE
			S_StartSound(player.mo, sfx_kc39, player)
		end
		
		player.custom1buffer = $ + 1
	else
		player.custom1buffer = 0
	end
	
	if AmIFloored
		player.yonicdoublejumped = 0
		player.bouncethokcount = 0
	end
	
	if (player.custom1buffer == 1 and not DoMatchNerfs)
	or (player.custom1buffer == (8/2)*TICRATE and DoMatchNerfs)
		if player.yonicdoublejumped
			S_StartSound(player.mo, sfx_s3kaa)
		else
			if player.becomebouncysonic >= 1
				player.becomebouncysonic = 0
			else
				player.becomebouncysonic = 1
			end
			S_StartSound(player.mo, sfx_cdfm23)
			if DoMatchNerfs
				S_StartSound(player.mo, sfx_kc52)
			end
		end
	end
	
	if player.becomebouncysonic == 1
	and not player.powers[pw_carry]
		player.jumpfactor = 0
	else
		player.jumpfactor = skins[player.mo.skin].jumpfactor
	end
	
	player.picoyoniclastframe = player.mo.frame
end)

addHook("AbilitySpecial", function(player)
	if player.mo.skin ~= "picoyonic"
	return end
	
	if player.becomebouncysonic
	return end
	
	if player.pflags & PF_THOKKED
	or player.bouncethokcount > 0
	return true end
	
	local doublespd = FixedMul(((39*FRACUNIT)/4), FixedDiv(7, 4))
	if player.mo.eflags & MFE_UNDERWATER
		doublespd = FixedMul($, FixedDiv(117, 200))
	end
	P_SetObjectMomZ(player.mo, doublespd)
	/*
	S_StartSound(player.mo, sfx_cdfm16)
	S_StartSound(player.mo, sfx_s3k47)
	*/
	S_StartSound(player.mo, sfx_cdfm37, player)
	player.mo.state = S_PLAY_SPRING
	player.yonicdoublejumped = 1
	player.pflags = $ & ~PF_SPINNING
	for i = 0, 31 do
		local angle = i * ANGLE_22h
		local distance = 10 * player.mo.scale
		local x = player.mo.x + FixedMul(sin(angle), distance)
		local y = player.mo.y + FixedMul(cos(angle), distance)
		local z = player.mo.z

		local explode = P_SpawnMobj(x, y, z, MT_DUST)
		explode.momx = FixedMul(sin(angle), distance)
		explode.momy = FixedMul(cos(angle), distance)
		explode.scale = player.mo.scale
	end
	player.pflags = $|PF_THOKKED
	return true
end)
