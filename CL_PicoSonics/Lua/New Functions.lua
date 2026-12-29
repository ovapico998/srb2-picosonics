// pico's NEW functions!
// rewritten versions of vanilla srb2 code
// to make bullets have the right target!
// load before all of the stuff bee-tee-dubs


// A_TurretFire
// rapidly fires a buncha bullets
// but for some reason it uses MF2_FIRING for it
// and we dislike that flag
// so both it and MF2_FIRING's thinking are separated here

local PS = PicoSonics

local function totalplayercount()
    local i = 0
    for p in players.iterate i = $+1 end
    return i
end

rawset(_G, "Pico_BigSonicAutomaticFire", function(actor, var1, var2)
	if not (actor and actor.valid) then return end

	local dist = FixedMul(2048*FRACUNIT, actor.scale)
	
	if var2
		dist = FixedMul(var2*FRACUNIT, actor.scale)
	end

	if not var1
		var1 = MT_TURRETLASER
	end
	
	local count = totalplayercount()
	local ib = 0
	while (P_SupermanLook4Players(actor) and ib < count) do
		if actor.target and actor.target.valid and (P_AproxDistance(actor.x - actor.target.x, actor.y - actor.target.y) < dist)
			actor.extravalue2 = 1
			actor.extravalue1 = var1
		end
		ib = $ + 1
	end
end)

// A_TurretStop
// we completely replace MF2_FIRING, so we gotta do THIS one too!

rawset(_G, "Pico_StopFire", function(actor, var1, var2)
	if not (actor and actor.valid) then return end
	
	actor.extravalue2 = 0
	actor.flags2 = $ & ~MF2_FIRING
	actor.flags2 = $ & ~MF2_SUPERFIRE
	
	if (actor.target and actor.info.activesound and not var1)
		S_StartSound(actor, actor.info.activesound)
	end
end)

// this is based off of the commit here, it's a wip afaik...?
// separates mf2_firing into it's own thing
// https://code.idtech.space/stjr/SRB2/commit/6032aa3cd1c2d55053971fb2738f6f4753306aa6
rawset(_G, "Pico_FiringThink", function(actor, var1, var2)
	if not (actor and actor.valid) then return end
	
	if not (actor.target and actor.target.valid) then return end
	
	local mytarg = actor.target
	local missile
	
	if (leveltime & 1)
		if mytarg and mytarg.player and mytarg.player and mytarg.player.powers[pw_carry] == CR_NIGHTSMODE
			local oldpoint = mobjinfo[actor.extravalue1].speed
			
			actor.angle = R_PointToAngle2(actor.x, actor.y, (mytarg.x + mytarg.momx), (mytarg.y + mytarg.momy))
			mobjinfo[actor.extravalue1].speed = FixedMul(60*FRACUNIT, actor.scale)
			missile = P_SpawnMissile(actor, mytarg, actor.extravalue1)
			mobjinfo[actor.extravalue1].speed = oldpoint
		else
			actor.angle = R_PointToAngle2(actor.x, actor.y, mytarg.x, mytarg.y)
			missile = P_SpawnMissile(actor, mytarg, actor.extravalue1)
		end
		
		if (missile and missile.valid)
			if actor.flags2 & MF2_SUPERFIRE
				missile.flags2 = $|MF2_SUPERFIRE
			end
			
			missile.target = actor // set's missile's target to the actor, fixing potential bugs with soc and stuff
			
			if actor.info.attacksound
				S_StartSound(missile, actor.info.attacksound)
			end
		end
	else
		actor.angle = R_PointToAngle2(actor.x, actor.y, mytarg.x, mytarg.y)
	end

end)

function PS.Random_Range(mini, maxi)
//rawset(_G, "PS.Random_Range", function(mini, maxi)
	if mini == nil
		mini = 0
	end
	if maxi == nil
		maxi = 0
	end
	
	local randomval = 0
	
	if SUBVERSION >= 16 // 2.2.16+ compatability prep
		randomval = random.range(mini, maxi)
	else
		randomval = P_RandomRange(mini, maxi)
	end
	return randomval
end
//end)

rawset(_G, 'L_Choose', function(...)
	local args = {...}
	local choice = PS.Random_Range(1,#args)
	return args[choice]
end)
// L_Choose
// Originally made by Clairebun.
// Useful for Bomb Sonic and whatnot.

rawset(_G, 'L_FixedLerp', function(val1,val2,amt)
	local p = FixedMul(FRACUNIT-amt,val1) + FixedMul(amt,val2)
	return p
end)
// L_FixedLerp
// Originally made by Clairebun.
// Mainly for Standing Sonic.