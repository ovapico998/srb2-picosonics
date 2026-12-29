local PS = PicoSonics

/*
freeslot(
	"MT_BOMBSONICMOLOTOV",
	"MT_BOMBSONICMOLOTOVFLAME",
	"MT_BOMBSONICMOLOTOVFLAMEREST",
	"S_NBOMB1",
	"S_NBOMB2",
	"S_NBOMB_EXPL1",
	"S_NBOMB_EXPL2",
	"S_NBOMB_EXPL3",
	"S_NBOMB_EXPL4",
	"S_NBOMB_EXPL5",
	"S_NBOMB_EXPL6",
	"S_NBOMB_EXPL7",
	"S_NBOMB_EXPL8",
	"S_NBOMB_EXPL3A",
	"S_NBOMB_EXPL4A",
	"S_NFLAME_DIE",
	"S_NFLAME_REST",
	"S_NFLAME_REST_SET",
	"S_NFLAME_FLY",
	"SPR_NBOM",
	"SPR_NARX",
	"SPR_NFLM",
	"SPR_NFLA",
	"sfx_dltex",
	"sfx_mltw",
	"sfx_nkit1",
	"sfx_nkit2",
	"sfx_nkit3",
	"sfx_nkit4",
	"sfx_nkht",
	"sfx_nknuk"
)
*/

rawset(_G, "nukagecutscenes", {
	nuking = 0,
	nukecutscene = 0,
	farded = 0,
	fardcutscene = 0
})

sfxinfo[sfx_mltw].caption = "Flip"
sfxinfo[sfx_dltex].caption = "Explosion"
sfxinfo[sfx_nkht].caption = "Glass Breaks"

sfxinfo[sfx_nkit1].caption = "Item Got!"
sfxinfo[sfx_nkit2].caption = "Item Got!"
sfxinfo[sfx_nkit3].caption = "Item Got!"
sfxinfo[sfx_nkit4].caption = "Item Got!"
sfxinfo[sfx_nkit5].caption = "Item Got!"

sfxinfo[sfx_nknuk].caption = "Nuclear Explosion"
sfxinfo[sfx_20nbm].caption = "Glass Breaks"

mobjinfo[MT_BOMBSONICMOLOTOVFLAME] = { // og - MT_CYBRAKDEMON_FLAMEREST
	doomednum = -1,             
	spawnstate = S_NFLAME_REST_SET,
	spawnhealth = 1000,                 
	reactiontime = 8,              
	painchance = MT_NULL,        
	speed = 20*FRACUNIT,    
	radius = 24*FRACUNIT,    
	height = 24*FRACUNIT,    
	mass = DMG_FIRE,       
	damage = 1,
	flags = MF_PAIN|MF_FIRE|MF_RUNSPAWNFUNC
}

mobjinfo[MT_BOMBSONICMOLOTOVFLAMEREST] = { // og - MT_CYBRAKDEMON_NAPALM_FLAMES
	doomednum = -1,
	spawnstate = S_NFLAME_FLY,
	spawnhealth = 1000,
	reactiontime = 8,
	painchance = MT_NULL,
	speed = 20*FRACUNIT,
	radius = 24*FRACUNIT,
	height = 24*FRACUNIT,
	flags = MF_NOBLOCKMAP|MF_MISSILE,
	deathstate = S_NFLAME_DIE
}

local function bombFloors(mo)
   if not (mo and mo.valid and mo.health) return end
    for x=mo.x, mo.x+mo.radius, mo.radius do
        for y=mo.y, mo.y+mo.radius, mo.radius do
            local ss = R_PointInSubsector(x,y)
            for fof in ss.sector.ffloors() do
                if (fof.flags & FF_BUSTUP) and (fof.flags & FF_EXISTS)
                and (mo.z==fof.topheight or mo.z+mo.height==fof.bottomheight
                or (mo.eflags & MFE_VERTICALFLIP and (mo.z==fof.bottomheight or mo.z-mo.height==fof.topheight)))
                    EV_CrumbleChain(ss.sector, fof)
                end
            end
        end
    end
end

addHook("MobjSpawn", function(mo)
	mo.hurtcooldown = TICRATE/5
	mo.imcolliding = 0
	if mo.imabomb == nil
		mo.imabomb = 0
	end
end, MT_BOMBSONICMOLOTOV)

// rsr functions useful for homing thinker
local function AmITeamed(player, player2)
	if not (player and player.valid and player2 and player2.valid) return end
	
	if (gametyperules & GTR_FRIENDLY) then return true end
	if (gametyperules & GTR_TEAMS) and player.ctfteam == player2.ctfteam then return true end
	if G_TagGametype() and (player.pflags & PF_TAGIT) == (player2.pflags & PF_TAGIT) then return true end
end

local function AngleTowardsAngle(angle, destAngle, maxTurn)
	angle = $ or 0
	destAngle = $ or 0
	if maxTurn == nil then maxTurn = ANGLE_22h end
	maxTurn = AngleFixed($)
	if maxTurn > 180*FRACUNIT then
		maxTurn = $ - 360*FRACUNIT
	end

	local delta = AngleFixed(angle - destAngle)
	if delta > 180*FRACUNIT then
		delta = $ - 360*FRACUNIT
	end

	if maxTurn < abs(delta) then
		if delta > 0 then
			angle = $ - FixedAngle(maxTurn)
		else
			angle = $ + FixedAngle(maxTurn)
		end
	else
		angle = destAngle
	end

	return angle
end

local function HomingRingAngleCheck(missile, enemy)
	if not (missile and missile.valid and enemy and enemy.valid) then return end

	-- Don't target enemies outside the missile's angle search!
	local angleTo = R_PointToAngle2(missile.x, missile.y, enemy.x, enemy.y)
	local distTo = R_PointToDist2(missile.x, missile.y, enemy.x, enemy.y)
	local pitchTo = R_PointToDist2(0, missile.z + missile.height/2, distTo, enemy.z + enemy.height/2)
	local angleDelta = AngleFixed(angleTo - missile.angle)
	local pitchDelta = AngleFixed(pitchTo - missile.pitch)

	if angleDelta > 180*FRACUNIT then angleDelta = $ - 360*FRACUNIT end
	if pitchDelta > 180*FRACUNIT then pitchDelta = $ - 360*FRACUNIT end

	if abs(angleDelta) > 30*FRACUNIT then return end
	if abs(pitchDelta) > 30*FRACUNIT then return end

	return true
end

local function HomingThinker(mo, radius, noPlayerSpeed)
	if not (mo and mo.valid) return end
	if not (mo.flags & MF_MISSILE) then return end
	
	local tracer = mo.tracer
	
	if not ((mo.tracer and mo.tracer.valid) and mo.tracer.health > 0)
		if radius == nil then radius = 640*FRACUNIT end
		radius = FixedMul($, mo.scale)
		local xShift = FixedMul(radius/2, cos(mo.angle))
		local yShift = FixedMul(radius/2, sin(mo.angle))
		local x1 = mo.x + xShift - radius
		local x2 = mo.x + xShift + radius
		local y1 = mo.y + yShift - radius
		local y2 = mo.y + yShift + radius
		
		local bestDist = 2*radius
		local bestTracer = nil
		local bestDistEnemy = 2*radius
		local bestTracerEnemy = nil
		
		searchBlockmap("objects", function(missile, enemy) // basically just rsr code :wilted_rose:
			if not (missile and missile.valid and enemy and enemy.valid and enemy.health > 0) then return end
			if missile.target == enemy then return end
			if not (enemy.flags & MF_SHOOTABLE) then return end
			if not (RSR.MOBJ_INFO) return end // if we have no ringsling revolution mobj info at all, can't run!
			if RSR.MOBJ_INFO and RSR.MOBJ_INFO[enemy.type] and RSR.MOBJ_INFO[enemy.type].nothomable then return end
			
			if not P_CheckSight(missile, enemy) then return end -- Don't target enemies outside the missile's view!
			//if not P_CheckSight(missile, enemy) then return end
			if missile and missile.valid and missile.target.player and missile.target.player.valid and enemy.player and enemy.player.valid
				if AmITeamed(missile.target.player, enemy.player) or (gametyperules & GTR_FRIENDLY) then return end
				if enemy.player.spectator return end
			end
			
			local dist = FixedHypot(FixedHypot(enemy.x - missile.x, enemy.y - missile.y), enemy.z - missile.z)
			if dist <= bestDist then
				bestDist = dist
				bestTracer = enemy
			end
			
			if ((enemy.flags & (MF_ENEMY|MF_BOSS)) or enemy.player and enemy.player.valid)
			and dist <= bestDistEnemy then
				bestDistEnemy = dist
				bestTracerEnemy = enemy
			end
		end, mo, x1, x2, y1, y2)
		if bestTracerEnemy and bestTracerEnemy.valid
			mo.tracer = bestTracerEnemy
			S_StartSound(mo, sfx_homitg)
			return
		end
		mo.tracer = bestTracer
		if (mo.tracer and mo.tracer.valid) then
			S_StartSound(mo, sfx_homitg)
		end
		return
	end
	
	local player = mo.tracer.player

	local angleTurn = ANGLE_22h
	if player and player.valid
		if not mo.isoundedmyalarm
			S_StartSound(mo.tracer, sfx_homiwn, player)
			mo.isoundedmyalarm = true
		end
		angleTurn = FixedAngle(4*FRACUNIT)
	end
	local angleTo = R_PointToAngle2(mo.x, mo.y, tracer.x, tracer.y)
	local distTo = R_PointToDist2(mo.x, mo.y, tracer.x, tracer.y)
	local pitchTo = R_PointToAngle2(0, mo.z + mo.height/2, distTo, tracer.z + tracer.height/2)
	
	mo.angle = AngleTowardsAngle($, angleTo, angleTurn)
	mo.pitch = AngleTowardsAngle($, pitchTo, angleTurn)

	local curSpeed = FixedHypot(FixedHypot(mo.momx, mo.momy), mo.momz)
	if not noPlayerSpeed and (player and player.valid) then -- Try to catch up with players, similar to the Deton
		curSpeed = FixedMul(3*player.normalspeed/4, tracer.scale)
	end

	P_InstaThrust(mo, mo.angle, FixedMul(cos(mo.pitch), curSpeed))
	mo.momz = FixedMul(sin(mo.pitch), curSpeed)
end

local function piercevisualplus(mo, checkval, color)
	if not (mo and mo.valid) return end
	
	if not color
		color = SKINCOLOR_RED
	end
	
	if checkval == nil
		checkval = 0
	end
	
	if checkval and leveltime%2
		local g = P_SpawnGhostMobj(mo)
		if g and g.valid
			g.color = color
			g.colorized = true
			g.destscale = $ * 2
		end
	end
end

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if mo.hurtcooldown > 0
		mo.hurtcooldown = $ - 1
	end
	if mo.imhoming == nil
		mo.imhoming = 0
	end

	bombFloors(mo)
	
	local dist
	
	if mo.imhoming
		HomingThinker(mo, 640*FRACUNIT, 1)
	end
	
	piercevisualplus(mo, mo.powershotted, SKINCOLOR_SANGRIA)
	piercevisualplus(mo, mo.pierce, SKINCOLOR_RED)
end, MT_BOMBSONICMOLOTOV)

addHook("PlayerThink", function(player)
	if nukagecutscenes.nuking == nil
	or nukagecutscenes.nuking == 0
	return end
	if nukagecutscenes.nuking
		player.exiting = ((14*TICRATE)/5)+1
		player.pflags = $ + PF_FINISHED
		S_StartSound(player.mo, sfx_nknuk, player)
		nukagecutscenes.nuking = 0
	end
end)

// kill/damage code
// originally, fang's singleplayer death would play a cutscene
// but this is, as far as i'm concerned, scrapped due to me not knowing how to hud
// or animate said hud
addHook("MobjMoveCollide", function(mover, notmover)
	/*
	if notmover and notmover.valid and notmover.player and notmover.player.powers[pw_invulnerability] <= 0
	and mover and mover.valid
	and (mover.hurtcooldown <= 0 or mover.momz < 0 or mover.imcolliding)
		if notmover.state == S_NBOMB_EXPL1 or notmover.state == S_NBOMB_EXPL2 or notmover.state == S_NBOMB_EXPL3 or notmover.state == S_NBOMB_EXPL4 or notmover.state == S_NBOMB_EXPL5
			mover.angle = PS.Random_Range(0, ANGLE_MAX)
			P_DamageMobj(notmover, mover, mover, 200)
			notmover.momz = 35*FRACUNIT
			P_InstaThrust(notmover, mover.angle, 50*FRACUNIT)
		end
	end
	*/

	if mover.z + mover.height < notmover.z or notmover.z + notmover.height < mover.z then return end
	
	if notmover and notmover.valid and mover and mover.valid and mover.target and mover.target.valid // remove targets for old behavior.
		//if not (RSR or RSR.GamemodeActive())
		if not mover.redrsrbombmode
			if multiplayer
				if notmover.flags & MF_BOSS
				or notmover.type == MT_FACESTABBER
				or notmover.type == MT_CRAWLACOMMANDER
				or notmover.type == MT_HIVEELEMENTAL
				or (notmover.health > 1 and notmover.info.painstate) // if we have a painstate and health, we're golden
					if not (notmover.flags2 & MF2_FRET)
						if notmover.health == 1 // hardcoded response if health is exactly one
							P_KillMobj(mover, nil, nil)
						else
							if notmover.health
								notmover.health = $ - 1
							else
								P_KillMobj(notmover, mover, mover.target)
							end
							if notmover.health
								P_DamageMobj(notmover, mover, mover.target)
							else
								P_KillMobj(mover, nil, nil)
							end
						end
					end
				end
			else
				if notmover.flags & MF_BOSS
				or notmover.type == MT_FACESTABBER
				or notmover.type == MT_CRAWLACOMMANDER
				or notmover.type == MT_HIVEELEMENTAL
				or (notmover.health > 1 and notmover.info.painstate) // if we have a painstate and health, we're golden
					notmover.health = 0
					if notmover.flags & MF_BOSS
						if notmover.type == MT_FANG
							nukagecutscenes.farded = 1
						else
							nukagecutscenes.nuking = 1
						end
					else
						S_StartSound(mover.target, sfx_nknuk, player)
					end
					P_KillMobj(notmover, mover, mover.target)
					P_KillMobj(mover, nil, nil)
				end
			end
		/*
		elseif notmover.flags & MF_BOSS
		or notmover.type == MT_FACESTABBER
		or notmover.type == MT_CRAWLACOMMANDER
		or notmover.type == MT_HIVEELEMENTAL
		or (notmover.health > 1 and notmover.info.painstate)
			notmover.rsrRealDamage = true
			P_DamageMobj(notmover, mover, mover.target, 30)
			notmover.rsrRealDamage = false
		*/
		elseif notmover ~= mover.target
		and not (AmITeamed(notmover.player, mover.player))
			notmover.rsrRealDamage = true
			P_DamageMobj(notmover, mover, mover.target, 30)
			notmover.rsrRealDamage = false
		end
		if notmover and notmover.valid
		and mover and mover.valid
			if notmover.type == MT_SPIKE
			or notmover.type == MT_WALLSPIKE
				P_KillMobj(notmover, mover, mover)
			end
		end
	end
end, MT_BOMBSONICMOLOTOV)

local function CheckAndCrumble(mo, sec)
  for fof in sec.ffloors()
    if not (fof.flags & FF_EXISTS) continue end -- Does it exist?
    if not (fof.flags & FF_BUSTUP) continue end -- Is it bustable?
    
    if mo.z + mo.height < fof.bottomheight continue end -- Are we too low?
    if mo.z > fof.topheight continue end -- Are we too high?

    -- Check for whatever else you may want to    

    EV_CrumbleChain(fof) -- Crumble
	P_KillMobj(mo, nil, nil) -- KILL OURSELVES!!! :zap:
  end
end

local function A_BombSonicTrapShot(actor, var1, var2, shoot)
	local frontoff = var1 >> 16
	local vertoff = var2 >> 16
	local x, y, z
	local speed
	local missile
	local type = var1 & 65535
	local theobjectiuse = type
	if shoot
		theobjectiuse = shoot 
	end
	
	x = actor.x + P_ReturnThrustX(actor, actor.angle, FixedMul(frontoff*FRACUNIT, actor.scale))
	y = actor.y + P_ReturnThrustY(actor, actor.angle, FixedMul(frontoff*FRACUNIT, actor.scale))
	if actor.eflags & MFE_VERTICALFLIP
		z = actor.z + actor.height - FixedMul(vertoff*FRACUNIT, actor.scale) - FixedMul(mobjinfo[theobjectiuse].height, actor.scale)
	else
		z = actor.z + FixedMul(vertoff*FRACUNIT, actor.scale)
	end
	
	missile = P_SpawnMobj(x, y, z, theobjectiuse)
	if not (missile and missile.valid)
		return false
	end
	
	if actor.eflags & MFE_VERTICALFLIP
		missile.flags2 = $|MF2_OBJECTFLIP
	end
	missile.scale = actor.scale
	missile.target = actor
	missile.angle = actor.angle
	speed = FixedMul(missile.info.speed, missile.scale)
	
	local vertang = FixedAngle((var2 & 32767)*FRACUNIT)
	if actor.eflags & MFE_VERTICALFLIP
		vertang = InvAngle(vertang) // flip ts
	end
	
	missile.momx = FixedMul(cos(vertang), FixedMul(cos(missile.angle), speed))
	missile.momy = FixedMul(cos(vertang), FixedMul(sin(missile.angle), speed))
	missile.momz = FixedMul(sin(vertang), speed)
	
	return missile
end

local useexperimental = 1

local function A_BombSonicMakeItRain(actor, var1, var2, targetmatch)
	if useexperimental == 1
		local offset = (48 + var2)<<16
		
		actor.flags2 = $|MF2_STRONGBOX
		
		local var3 = offset + 90
		
		local bomb = 
		A_BombSonicTrapShot(actor, var1, var3)
		if bomb and bomb.valid
		and targetmatch
			bomb.target = actor.target
		end
		
		for i = 0, 7, 1 do
			actor.angle = $ + ANGLE_45
			
			local var4 = offset + (i & 1) and 80 or 85
			/*
			if i & 1
				var4 = offset + 85
			end
			*/
			
			local bomb2 = A_BombSonicTrapShot(actor, var1, var4)
			
			if bomb2 and bomb2.valid
			and targetmatch
				bomb2.target = actor.target
			end
			
		end
		
		actor.extravalue2 = 0
	else
		A_Boss5MakeItRain(actor, var1, var2)
	end
end

local function MolotovFire(actor, var1, var2)
	if not (actor and actor.valid) then return end
	
	local imheist = 0
	if FangsHeist
		if multiplayer
		and FangsHeist.isMode()
			imheist = 1
		end
	end
	local mpdisable = (multiplayer and not ps_bombmultifire.value)
	
	local disablefire = (gametyperules & GTR_RINGSLINGER or imheist or mpdisable)
	
	local forcefire = 0
	
	if not (disablefire or (ps_matchnerfs.value and gametyperules & GTR_RINGSLINGER) or actor.imabomb)
	or forcefire
		A_BombSonicMakeItRain(actor, var1, var2, false)
		if PS.legacysupport
			S_StartSound(actor, sfx_20fbrs)
		else
			S_StartSound(actor, sfx_s3k70)
		end
	end
	if actor.imabomb
	and not forcefire
		local bombtype = MT_FBOMB
		if not (disablefire and ps_matchnerfs.value)
			bombtype = MT_BOMBSONICMOLOTOV // switch bombs to normal ones if we have fire
		end
		if bombtype ~= nil
			A_BombSonicMakeItRain(actor, bombtype, var2, true) // spawn a bomb type, instead of our normal fire
		end
	end
end

local function MolotovGlassSound(actor, var1, var2)
	if not (actor and actor.valid) then return end
	// var2 will function as the legacy sound instead of whatever the default one does
	// could use playsound, but i like to keep it like the old days
	if PS.legacysupport
		A_PlaySound(actor, var2, 1)
		// a very hacky fix for stopping the death sound
		// deltarune didn't exist back in the mid 2000s!
		S_StopSoundByID(actor, actor.info.deathsound)
		// the sound itself might have, however. that's why i might remove this hacky fix
	else
		A_PlaySound(actor, var1, 1)
	end
end

addHook("MobjLineCollide", function(mo, line)
  for _, sec in ipairs({line.frontsector, line.backsector})
    CheckAndCrumble(mo, sec)
  end
end, MT_BOMBSONICMOLOTOV)

addHook("MobjDeath", function(mo, infl, src, dmgtype)
	/*
	if PS.legacysupport
		S_StartSound(mo, sfx_20nbm)
	else
		S_StartSound(mo, sfx_nkht)
	end
	*/
	mo.imcolliding = 1
end, MT_BOMBSONICMOLOTOV)

mobjinfo[MT_BOMBSONICMOLOTOV] = {
	//$Name Molotov
	//$Sprite NBOMA0
	//$Category PicoSonics
	doomednum = -1,
	spawnstate = S_NBOMB1,
	spawnhealth = 1,
	seesound = sfx_None, // seesound = sfx_s3k51,
	reactiontime = 0,
	painchance = 0,
	deathstate = S_NBOMB_EXPL7,
	deathsound = sfx_dltex,
	//deathsound = sfx_None,
	speed = 20*FRACUNIT,
	radius = 24*FRACUNIT,
	height = 48*FRACUNIT,
	activesound = sfx_s3k99,
	flags = MF_NOBLOCKMAP|MF_MISSILE
}

// the bomb itself
states[S_NBOMB1] =	{SPR_NBOM,	A,	1,	A_GhostMe,	0,	0,	S_NBOMB2}
states[S_NBOMB2] =	{SPR_NBOM,	B,	1,	A_GhostMe,	0,	0,	S_NBOMB1}

// resting flame
states[S_NFLAME_REST_SET] =	{SPR_NFLA,	D|FF_FULLBRIGHT|FF_TRANS30,	1,	A_SetFuse,	10*TICRATE,	0,	S_NFLAME_REST}
states[S_NFLAME_REST] =	{SPR_NFLA,	FF_FULLBRIGHT|FF_TRANS30|FF_ANIMATE|A,	-1,	nil,	3,	3,	S_NFLAME_REST}

// flying flame
states[S_NFLAME_FLY] =	{SPR_NFLM,	FF_FULLBRIGHT|FF_ANIMATE|A,	-1,	nil,	5,	2,	S_NFLAME_FLY}
states[S_NFLAME_DIE] =	{SPR_NFLM, FF_FULLBRIGHT, 0, A_SpawnObjectRelative, 0, MT_BOMBSONICMOLOTOVFLAME, S_NULL} // spawn flame upon death duhhhh

// bomb explode
states[S_NBOMB_EXPL7] =	{SPR_NARX,	D|FF_FULLBRIGHT,	1,	MolotovGlassSound,	sfx_nkht,	sfx_20nbm,	S_NBOMB_EXPL8} // var2 is old sound
states[S_NBOMB_EXPL8] =	{SPR_NARX,	D|FF_FULLBRIGHT,	1,	A_SetScale,	2*FRACUNIT,	0,	S_NBOMB_EXPL1} // makes a bigger explosion
states[S_NBOMB_EXPL1] =	{SPR_NARX,	D|FF_FULLBRIGHT,	1,	A_SetObjectFlags,	MF_NOCLIP|MF_NOGRAVITY|MF_NOBLOCKMAP,	0,	S_NBOMB_EXPL2}
states[S_NBOMB_EXPL2] =	{SPR_NARX,	C|FF_FULLBRIGHT,	1,	A_Boss5BombExplode,	MT_TNTDUST,	0,	S_NBOMB_EXPL3A}
states[S_NBOMB_EXPL3A] =	{SPR_NARX,	C|FF_FULLBRIGHT,	1,	A_SetScale,	FRACUNIT,	0,	S_NBOMB_EXPL3}
states[S_NBOMB_EXPL3] =	{SPR_NARX,	B|FF_FULLBRIGHT,	1,	MolotovFire,	MT_BOMBSONICMOLOTOVFLAMEREST,	0,	S_NBOMB_EXPL4A}
states[S_NBOMB_EXPL4A] =	{SPR_NARX,	D|FF_FULLBRIGHT,	1,	A_SetScale,	2*FRACUNIT,	0,	S_NBOMB_EXPL4}
states[S_NBOMB_EXPL4] =	{SPR_NARX,	D|FF_FULLBRIGHT,	2,	A_None,	0,	0,	S_NBOMB_EXPL5}
states[S_NBOMB_EXPL5] =	{SPR_NARX,	D|FF_FULLBRIGHT,	3,	A_None,	0,	0,	S_NBOMB_EXPL6}
states[S_NBOMB_EXPL6] =	{SPR_NULL,	A,	2*TICRATE,	A_None,	0,	0,	S_NULL}

freeslot(
	"MT_PICOMOLOTOVNEO",
	"S_MOLOTOVNEOSPAWN"
)

mobjinfo[MT_PICOMOLOTOVNEO] = {
	doomednum = -1,
	spawnstate = S_MOLOTOVNEOSPAWN,
	spawnhealth = 1,
	reactiontime = 0,
	painchance = 0,
	deathstate = S_NULL,
	//deathsound = sfx_None,
	speed = 0*FRACUNIT,
	radius = 1*FRACUNIT,
	height = 1*FRACUNIT,
	flags = MF_NOBLOCKMAP|MF_MISSILE|MF_NOGRAVITY
}

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	mo.flags2 = $|MF2_DONTDRAW
	mo.momx = 0
	mo.momy = 0
	mo.momz = 0
	
	if not (mo.target and mo.target.valid) return P_RemoveMobj(mo) end
	if not (mo.target.player and mo.target.player.valid) return P_RemoveMobj(mo) end
	
	local bomb = P_SpawnMobjFromMobj(mo, 0, 0, 0, MT_BOMBSONICMOLOTOV)
	
	if not (bomb and bomb.valid) return end
	
	local player = mo.target.player
	local speed = 15*FRACUNIT
	if mo.target.ringslinger and mo.target.ringslinger.powers and mo.target.ringslinger.powers[RSPOWER_POWERTOSS]
		speed = 35*FRACUNIT
	end
	
	bomb.target = mo.target -- set target so we cant hurt ourselves
	P_InstaThrust(bomb, mo.target.angle, FixedMul(speed, cos(player.aiming))) -- horizontal momentum base
	S_StartSound(bomb, L_Choose(sfx_nkit1, sfx_nkit2, sfx_nkit3, sfx_nkit4, sfx_nkit5))
	bomb.momy = $ + mo.target.momy // then we add
	bomb.momx = $ + mo.target.momx // the target's current momentum to our speed
	bomb.momz = FixedMul((speed), sin(player.aiming)) + mo.target.momz -- vertical
	if mo.target.ringslinger and mo.target.ringslinger.powers
		if mo.target.ringslinger.powers[RSPOWER_POWERTOSS]
			bomb.powershotted = 1
		else
			bomb.powershotted = 0
		end
		if mo.target.ringslinger.powers[RSPOWER_PIERCE]
			bomb.pierce = true
		else
			bomb.pierce = false
		end
	else
		bomb.powershotted = 0
		bomb.pierce = 0
	end
	P_RemoveMobj(mo) -- we are done with this mobj now!
	
end, MT_PICOMOLOTOVNEO)

states[S_MOLOTOVNEOSPAWN] =	{SPR_NULL,	A,	-1,	nil,	0,	0,	S_NULL}