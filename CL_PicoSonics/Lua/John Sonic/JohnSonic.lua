local PS = PicoSonics

local SPIND_NUMB = 6
local SPINDASHLIMIT = 4*TICRATE

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	
	player.johnspindashtimer = 0
	player.johnabilitychargetime = 0
end)

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if player.mo.health <= 0 return end
	if player.mo.skin != "picojohnic" return end
	
	local matchnerfs = (gametyperules & GTR_RINGSLINGER and ps_matchnerfs.value)
	
	if player.johnsonicairspindashing == nil
		player.johnsonicairspindashing = 0
	end
	
	if player.johnairboostspeed == nil
		player.johnairboostspeed = 0
	end
	
	if player.johnyesijumped == nil
		player.johnyesijumped = 0
	end
	
	if player.johnspindashtimer == nil
		player.johnspindashtimer = 0
	end
	
	if player.johnabilitychargetime == nil
		player.johnabilitychargetime = 0
	end
	
	local mindash = player.mindash
	local maxdash = player.maxdash
	
	if P_IsObjectOnGround(player.mo)
		player.johnairboostspeed = 0
	end
	
	local groundpoundspeed = 25*FRACUNIT
	
	if player.johnabilitycharge
		if player.exiting
			player.pflags = $ & ~PF_JUMPED
			player.pflags = $|PF_THOKKED
			player.mo.state = S_PLAY_FALL
			S_StartSound(player.mo, sfx_s3k51)
			P_InstaThrust(player.mo, player.mo.angle, 0*FRACUNIT)
			P_SetObjectMomZ(player.mo, 0*FRACUNIT)
			player.johnabilitycharge = 0
			player.johnabilitychargetime = 0
		else
			if player.cmd.buttons & BT_JUMP
				player.pflags = $ & ~PF_SPINNING
				player.johnabilitychargetime = $ + 1
				L_DoBrakes(player.mo, player.mo.friction)
				if player.mo.momz*P_MobjFlip(player.mo) <= 0
					P_SetObjectMomZ(player.mo, 0)
				end
				if player.johnabilitychargetime == TICRATE/2
				or player.johnabilitychargetime == TICRATE
				or player.johnabilitychargetime == 3*TICRATE/2
				//and player.johnabilitychargetime <= 3*TICRATE/2
					S_StartSound(player.mo, sfx_s227)
				end
			else
				local horizspeed
				local vertspeed
				if player.johnabilitychargetime < TICRATE/2	
					horizspeed = 0*FRACUNIT
					vertspeed = 0*FRACUNIT
					player.mo.momx = $ * 8/10
					player.mo.momy = $ * 8/10
				elseif player.johnabilitychargetime >= TICRATE/2 and player.johnabilitychargetime < TICRATE
					vertspeed = 7*FRACUNIT
					horizspeed = 35*FRACUNIT
				elseif player.johnabilitychargetime >= TICRATE and player.johnabilitychargetime < 3*TICRATE/2
					vertspeed = 14*FRACUNIT
					horizspeed = 49*FRACUNIT
				elseif player.johnabilitychargetime >= 3*TICRATE/2
					vertspeed = 21*FRACUNIT
					horizspeed = 63*FRACUNIT
				end
				if player.powers[pw_super]
					horizspeed = $ * 11/8
					vertspeed = $ * 11/8
				end
				if player.mo.flags2 & MF2_TWOD
				or maptol & TOL_2D
					horizspeed = $ / 2
				end
				if matchnerfs
					if vertspeed
						vertspeed = min($, 14*FRACUNIT)
					end
					if horizspeed
						horizspeed = min($, 56*FRACUNIT)
					end
				end
				if player.johnabilitychargetime >= TICRATE/2
					P_InstaThrust(player.mo, player.mo.angle, horizspeed)
				end
				if player.cmd.buttons & BT_SPIN
				and player.johnabilitychargetime >= TICRATE/2
					if vertspeed > groundpoundspeed
						groundpoundspeed = vertspeed
					end
				end
				P_SetObjectMomZ(player.mo, vertspeed)
				if player.johnabilitychargetime >= TICRATE/2
					player.pflags = $|PF_THOKKED
					player.mo.state = S_PLAY_PAIN
					player.johnpain_twirl = true
					S_StartSound(player.mo, sfx_kc5b)
				else
					player.pflags = $ & ~PF_JUMPED
					player.pflags = $|PF_THOKKED
					player.mo.state = S_PLAY_FALL
					S_StartSound(player.mo, sfx_s3k51)
				end
				player.johnabilitycharge = 0
				player.johnabilitychargetime = 0
			end
		end
	end
	
	if P_IsObjectOnGround(player.mo)
	or (player.mo.eflags & MFE_GOOWATER)
	or (P_PlayerInPain(player))
	or (player.pflags & PF_SLIDING)
	or (player.powers[pw_justsprung])
	or player.mo.state == S_PLAY_GASP
		player.johnabilitycharge = 0
		player.johnabilitychargetime = 0		
	end

	if (P_PlayerInPain(player))
	or (player.pflags & PF_SLIDING)
	or (player.powers[pw_justsprung])
	or player.mo.state == S_PLAY_GASP
		player.johngroundpounding = false
	end
	
	if player.mo.state == S_PLAY_PAIN
	and player.johnpain_twirl == true
		if player.cmd.buttons & BT_SPIN
		and not player.johngroundpounding
			player.johngroundpounding = true
			P_SetObjectMomZ(player.mo, -groundpoundspeed)
			S_StartSound(player.mo, sfx_s3k51)
		end
	end
	
	if P_IsObjectOnGround(player.mo)
	and player.johngroundpounding == true
		player.johngroundpounding = false
		if player.cmd.buttons & BT_SPIN
			player.pflags = $|PF_SPINNING
			S_StartSound(player.mo, sfx_spin)
			player.mo.state = S_PLAY_ROLL
		else
			P_SetObjectMomZ(player.mo, 12*FRACUNIT)
			player.mo.state = S_PLAY_SPRING
			S_StartSound(player.mo, sfx_spring)
			player.pflags = $|PF_JUMPED
		end
	end
	
	if not P_IsObjectOnGround(player.mo)
	and not P_PlayerInPain(player)
	and not (player.pflags & PF_SLIDING)
	and not player.exiting
	and not player.johnabilitycharge
	and player.mo.state ~= S_PLAY_GASP
		// state 1: start
		// this phase initializes values, as well as setting your speed and the like
		// ya stop, and ya spindash. all you need to know
		if (player.cmd.buttons & BT_CUSTOM1) and player.pflags & PF_JUMPED and not player.custom1down
		// and not (player.pflags & PF_SPINNING)
			//player.mo.momx = player.cmomx
			//player.mo.momy = player.cmomy
			player.mo.momx = player.mo.momx*28/30
			player.mo.momy = player.mo.momy*28/30
			if player.pflags & PF_JUMPED
				player.johnyesijumped = 1
			end
			player.pflags = $ & ~PF_JUMPED|PF_THOKKED|PF_SPINNING
			//player.pflags = $|PF_SPINNING
			player.johnsonicairspindashing = 1
			player.custom1down = true
			player.johnairboostspeed = mindash
			player.mo.state = S_PLAY_SPINDASH
			if not (player.spectator)
				S_StartSound(player.mo, sfx_spndsh)
			end
		elseif (player.cmd.buttons & BT_CUSTOM1) and player.johnsonicairspindashing and player.johnyesijumped
		and (player.mo.state == S_PLAY_SPINDASH or player.mo.state == S_PLAY_ROLL)
			// state 2: charging
			// this is a big phase because this is what... well, charges the spindash
			// sound code comes here, the dashspeed increases...
			// anything wanted to be done in the middle of spindashing, do here.
			
			if player.johnspindashtimer >= SPINDASHLIMIT * 2
				P_SetObjectMomZ(player.mo, -3*FRACUNIT)
			else
				P_SetObjectMomZ(player.mo, 0)
				player.mo.momz = 0
			end
			
			/*
			if player.speed > 0
				P_Thrust(player.mo, player.mo.angle, -4*FRACUNIT)
			elseif player.speed <= 0
				P_InstaThrust(player.mo, player.mo.angle, 0)
				player.mo.momz = 0
			end
			*/
			if player.johnspindashtimer >= SPINDASHLIMIT
			or player.cmd.buttons & BT_JUMP
				L_DoBrakes(player.mo, player.mo.friction)
			else
				if leveltime % 2 == 0
					L_DoBrakes(player.mo, player.mo.friction)
				end
			end
			if player.speed <= 2*player.mo.scale
				P_InstaThrust(player.mo, player.mo.angle, 0)
				player.mo.momx = 0
				player.mo.momy = 0
			end
			//if player.speed >= 5*player.mo.scale
				/*
				player.johnsonicairspindashing = 0
				player.johnairboostspeed = 0
				player.mo.state = S_PLAY_ROLL
				S_StartSound(player.mo, sfx_spin)
				*/
			//else
				if player.johnairboostspeed < mindash
					player.johnairboostspeed = mindash
				end
				if player.johnairboostspeed > maxdash
					player.johnairboostspeed = maxdash
				end
				
				player.johnspindashtimer = $ + 1
				
				if (player.johnairboostspeed < maxdash and mindash ~= maxdash)
					if player.prevjohnairboostspeed == nil
						player.prevjohnairboostspeed = player.johnairboostspeed
					end
					local soundcalc = (SPIND_NUMB*(player.johnairboostspeed - mindash))/(maxdash - mindash)
					
					player.johnairboostspeed = $ + FRACUNIT
					
					if ((not player.spectator) and soundcalc != (6*(player.johnairboostspeed - mindash))/(maxdash - mindash))
						S_StartSound(player.mo, sfx_spndsh)
					end
				end
				if (not (leveltime % 5))
					P_SpawnSpinMobj(player,	player.thokitem)
				end
			//end
		elseif (not player.custom1down) and (player.johnsonicairspindashing)
		and not (P_IsObjectOnGround(player.mo))
			// state 3: zoom
			// zooms out of a spindash. if you're in goop or you're starting a race, it'll not work
			player.johnsonicairspindashing = 0
			if (player.powers[pw_carry] == CR_BRAKGOOP)
				player.johnairboostspeed = 0
			end
			
			local racetimer = leveltime < 4*TICRATE
			local dowerace = (not ((gametyperules & GTR_RACE) and racetimer))
			
			if dowerace
				if player.johnairboostspeed
					player.mo.state = S_PLAY_ROLL
					player.pflags = $|PF_SPINNING
					local dashvalue = min(player.speed + (FixedMul(player.johnairboostspeed, player.mo.scale)), (maxdash + 60*player.mo.scale))
					if matchnerfs
						dashvalue = FixedMul(player.johnairboostspeed, player.mo.scale)
					end
					local jumpvalue = FixedMul(player.johnairboostspeed, FixedDiv(25*FRACUNIT, 70*FRACUNIT))
					if player.cmd.buttons & BT_JUMP
						P_SetObjectMomZ(player.mo, jumpvalue)
					else
						P_InstaThrust(player.mo, player.mo.angle, dashvalue)
					end
				else
					if not P_IsObjectOnGround(player.mo)
						player.mo.state = S_PLAY_FALL
					else
						player.mo.state = S_PLAY_STND
					end
					player.pflags = $ & ~PF_SPINNING
				end
				
				if not (player.spectator)
					S_StartSound(player.mo, sfx_zoom)
				end
			end
			
			player.johnairboostspeed = 0
			player.prevjohnairboostspeed = nil
			player.johnyesijumped = 0
			player.johnspindashtimer = 0
			player.johnabilitycharge = 0
			player.johnabilitychargetime = 0
		end
	end
	
	if player.cmd.buttons & BT_CUSTOM1
	and player.mo.health > 0
	and player.playerstate == PST_LIVE
		player.custom1down = true
	else
		player.custom1down = false
	end
end)

/*

hud.add(function(v, player)
	if player.johnairboostspeed
		v.drawNum(18, 150, player.johnairboostspeed/FRACUNIT)
	end
	if player.prevjohnairboostspeed
		v.drawNum(18, 130, player.prevjohnairboostspeed/FRACUNIT)
	end
	if player.dashspeed
		v.drawNum(18, 110, player.dashspeed/FRACUNIT)
	end
	if player.mindash
		v.drawNum(36, 90, player.mindash)
	end
	if player.mindash
		v.drawNum(36, 70, player.maxdash)
	end
	if ((6*(player.johnairboostspeed - player.mindash))/(player.maxdash - player.mindash) ~= nil)
		v.drawNum(36, 50, (6*(player.johnairboostspeed - player.mindash))/(player.maxdash - player.mindash))
	end

	if player.johnspindashtimer
		v.drawNum(36, 150, player.johnspindashtimer)
	end
end)

*/

local function johnpain_flingspin(mo)
	//assign player to a variable to make our lives a little bit easier (and our code a little bit readable)
	local player = mo.player
	//is player.johnpain_angle assigned? if not, create it.
	if player.johnpain_angle == nil then
		player.johnpain_twirl = false
		player.johnpain_angle = 0	//starts at 0
	end
	//clear the spring twirl flag when we are at 0 momz...?
	if mo.skin != "picojohnic" -- if we're not john sonic...
		player.johnpain_twirl = false -- no twirls allowed. because this script is for our boy only.
	end
	if (P_IsObjectOnGround(mo) or mo.state ~= S_PLAY_PAIN) and player.johnpain_twirl == true then
		player.johnpain_twirl = false
	end
	//are we currently in the spring animation?
	if mo.state == S_PLAY_PAIN and player.johnpain_twirl == true then
		//add to our twirl angle
		player.johnpain_angle = player.johnpain_angle + FixedAngle(abs(mo.momz) * 3)
		//make our draw angle twirl angle, therefore showing us spinning when we hit a spring
		player.drawangle = player.johnpain_angle
	end
end

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.player and mo.skin == "picojohnic") return end

	johnpain_flingspin(mo)

end, MT_PLAYER)

addHook("AbilitySpecial", function(player)
	if player.mo.skin != "picojohnic"
		return 
	end
	if player.pflags&PF_THOKKED
		return true
	end
	
	player.mo.state = S_PLAY_JUMP
	player.johnabilitycharge = 1
	S_StartSound(player.mo, sfx_s1c0)
	/*
	local actionspd = FixedMul(player.mo.scale, player.actionspd)
	if player.mo.eflags & MFE_UNDERWATER
		actionspd = $/2
	end
	P_InstaThrust(player.mo, player.mo.angle, actionspd)
	P_SpawnThokMobj(player)
	S_StartSound(player.mo, sfx_thok)
	player.pflags = $|PF_THOKKED
	*/
	return true
end)

local johntaunttimer = 2*TICRATE

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin ~= "picojohnic" return end
	
	player.johntaunttimer = 0
end)

addHook("PlayerThink", function(p)
	if not (p and p.mo and PicoFDChar[p.mo.skin] and PicoFDChar[p.mo.skin].taunts) then return end
	if not p.mo.skin == "picojohnic" return end
	local cmd = p.cmd
	local pmo = p.mo

	if p.johntaunttimer == nil then p.johntaunttimer = 0 end

	if (cmd.buttons & BT_CUSTOM2) and not (p.lastbuttons & BT_CUSTOM2)
	and not p.johntaunttimer then
		local voices = PicoFDChar[p.mo.skin].taunts
		local randomtaunt = voices[PS.Random_Range(1, #voices)]
		S_StartSound(pmo, randomtaunt)
		p.johntaunttimer = johntaunttimer
	end

	if p.johntaunttimer then p.johntaunttimer = $-1 end
end)