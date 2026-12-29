/*
if not sugoi
	rawset(_G, "sugoi", {}); // sugoi support
end
*/
// moved to freeslot

// all freeslots moved to dedicated file
/*
freeslot(
"sfx_20bnc"
)
*/

// legacy sound captions
sfxinfo[sfx_20bnc].caption = "Bubble bounce"
sfxinfo[sfx_20thok].caption = "Thok"
sfxinfo[sfx_20zoom].caption = "Spin launch"
sfxinfo[sfx_20spng].caption = "Spring"
sfxinfo[sfx_20fbrs].caption = "Burst"

local PS = PicoSonics

local function CheckBouncySkin(mo)
	if mo.skin == "bouncesonic"
	or (mo.skin == "picoyonic" and mo.player.becomebouncysonic)
		return true
	end
	return false
end

// function from ovaknux by frosti
// breaks fof floors when stepping on them
// or in this case, groundpounding on them

local function stepBreak(mo)
    if not (mo and mo.valid and mo.health) return end
    for x=mo.x,mo.x+mo.radius,mo.radius
        for y=mo.y,mo.y+mo.radius,mo.radius
            local ss = R_PointInSubsector(x,y)
            for fof in ss.sector.ffloors()
                if (fof.flags & FF_BUSTUP) and (fof.flags & FF_EXISTS)
                and (mo.z==fof.topheight or mo.z+mo.height==fof.bottomheight
                or (mo.eflags & MFE_VERTICALFLIP and (mo.z==fof.bottomheight or mo.z-mo.height==fof.topheight)))
                    EV_CrumbleChain(ss.sector, fof)
                end
            end
        end
    end
end

// super form prevents damage on death pits
// you'll fly out of them instead!
// speedrun strats? har har har!
addHook("ShouldDamage", function(mo, infl, src, dmg, dmgtype)
	if not (mo and mo.valid) return end // if we're valid, continue on
	//if infl and infl.valid return end // we don't want an inflictor
	//if src and src.valid return end // or a source
	
	if mo.skin != "bouncesonic" return end // we wanna be our bouncy sonic guy
	if mo.player.powers[pw_super] < 1 return end // and be the bouncing hedgehog! (super)
	
	if dmgtype == DMG_DEATHPIT // if we're in a deathpit...
		mo.state = S_PLAY_SPRING // do an animation,
		S_StartSound(mo.player.mo, sfx_cdfm16) // play a sound,
		mo.player.pflags = $ & PF_JUMPED // set our jump flag,
		P_SetObjectMomZ(mo, ((39*FRACUNIT)/4)*6) // fling,
		return false // and not die.
	end
end, MT_PLAYER) // only for players! (mo is our player.)

// match nerfs
// may also have stuff for lil sonic...? and future chars too?
// atm only makes bouncy bounce a little lower than normal and slows down the 2nd thok
// enables/disables, admin only, defaults to on

addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid)
	return end
	//if player.mo.skin != "bouncesonic"
	if not CheckBouncySkin(player.mo)
	return end
	if player.playerstate == PST_DEAD or player.playerstate == PST_REBORN
	return end
	if player.powers[pw_carry] == CR_NIGHTSMODE
		return // maybe i'll do some custom nights mode code later. rn though?
	end // nothing... just as john srb2 intended
	
	local AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.floorz == player.mo.z)
	if player.mo.eflags & MFE_VERTICALFLIP
		AmIFloored = (P_IsObjectOnGround(player.mo) or player.mo.eflags & MFE_JUSTHITFLOOR or player.mo.ceilingz == player.mo.z)
	end
	
	local nobounce = (player.cmd.buttons & BT_CUSTOM1 and abs(player.speed) <= 9*FRACUNIT) or player.bouncyimwaiting or player.milnekick
	if player.mo.skin == "picoyonic" // if we're yonic
		nobounce = 0 // YOU CAN SWITCH OUT OF IT, KNUCKLEHEAD!
	end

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
	
	// fang heist support
	// basically, when exiting fang's heist, bouncy won't try to bounce (makes a funky noise)
	// and he can damage when groundpounding
	// fun stuff
	
	if FangsHeist
	and FangsHeist.isMode()
	and multiplayer
		player.bouncyfangheist = 1
	else
		player.bouncyfangheist = 0
	end
	
	if not player.bouncyfangheist
		player.bouncyfangheistexiting = 0
	else
		if player.heist.exiting
			player.bouncyfangheistexiting = 1
		else
			player.bouncyfangheistexiting = 0
		end
	end
	
	// sugoi
	if player.ui != nil // if ui exists
	and player.ui.mode != nil // and mode exists...
	// we've loaded sugoi! probably i'll add more funny checks because ui is very general
		if player.ui.mode != 0 // if our ui mode is not 0...
		or sugoi.currentVoteInfo.voting // or we're voting...
			player.bouncesugoiui = 1 // we're in a hud, stop bouncing later on
		else
			player.bouncesugoiui = 0 // otherwise we're not
		end
	else
		player.bouncesugoiui = 0 // and if we don't load sugoi then it's always 0
	end
	
	if player.bouncygroundpounding
		stepBreak(player.mo)
	end
	
	// a lotta random stuff will be here
	// mostly just misc variables used later on
	// lotsa single lines here
	
	// land timer functionality
	// the bounce animation jsyk
	//if player.mo.eflags & MFE_JUSTHITFLOOR
	if AmIFloored
	and not nobounce
		player.bouncelandtimer = 5
	end
	if player.powers[pw_justsprung]
		player.bouncelandtimer = 2
	end
	if player.imfalling == nil
		player.imfalling = 0
	end
	
	if player.powers[pw_justsprung]
	or P_PlayerInPain(player)
	or P_IsObjectInGoop(player.mo)
		if player.bouncygroundpounding
			player.bouncygroundpounding = false
			if player.powers[pw_justsprung]
				S_StartSound(player.mo, sfx_sprong)
				if player.powers[pw_super]
					P_SetObjectMomZ(player.mo, 16*FRACUNIT, true)
				elseif (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
					P_SetObjectMomZ(player.mo, 10*FRACUNIT, true)
					S_StartSound(player.mo, sfx_wdjump)
				else
					P_SetObjectMomZ(player.mo, 6*FRACUNIT, true)
				end
			end
		end
	end
	
	
	if (abs(player.speed) < FRACUNIT/2) // if we're below an even LOWER speed... basically idle...
	and not (player.cmd.sidemove or player.cmd.forwardmove)
	and player.bouncywaittoggle
		if player.bouncewaittimer <= 4*TICRATE
			player.bouncewaittimer = $ + 1
		else
			player.bouncyimwaiting = 1
			if player.cmd.buttons & BT_JUMP
			and P_IsObjectOnGround(player.mo)
				player.pflags = $|PF_STARTJUMP
				P_SetObjectMomZ(player.mo, (39*FRACUNIT)/4)
				player.bouncywaitset = 0
				player.bouncyimwaiting = 0
				player.bouncewaittimer = 0
				player.pflags = $ & ~PF_SPINNING
				player.pflags = $ & ~PF_THOKKED
				player.pflags = $|PF_JUMPED
				player.mo.state = S_PLAY_JUMP
				S_StartSound(player.mo, sfx_jump)
			end
		end
	else // but if we move...
		player.bouncewaittimer = 0 // it's 0.
		player.bouncyimwaiting = 0 // and we aren't waiting
		player.bouncywaitset = 0 // and we'll refresh our wait state...
	end
	/*
	if AmIFloored and player.bouncyimwaiting
		player.mo.state = S_PLAY_WAIT
		player.mo.tics = max($, 7)
		player.mo.frame = SPR2_WAIT|FF_ANIMATE
	end
	*/
	
	// waiting
	
	// are we falling?
	// mainly for boss damage n whatever
	if player.mo.momz < 0*FRACUNIT
		player.imfalling = 1
	else
		player.imfalling = 0
	end
	
	// land timer functionality
	// notably also sets the ilanded variable too
	
	if player.bouncelandtimer > 0
		player.bouncelandtimer = $ - 1
		player.ilanded = true
	else
		player.ilanded = false
	end

	// water gravity
	// it's aboooooout 50%
	// it's like 52% actually but it's close enough bro
	local gravitystuff = 3/2
	if player.mo.eflags & MFE_UNDERWATER and not P_IsObjectInGoop(player.mo)
		gravitystuff = 2
	else
		gravitystuff = 1
	end

	/*
	if not P_IsObjectOnGround(player.mo)
		player.ilanded = 0
	end
	*/
	
	// if we're not bouncing and on the floor we ought to not groundpound
	// cuz animation stuff mostly
	
	//if P_IsObjectOnGround(player.mo) and (player.bouncyimwaiting or player.cmd.buttons & BT_CUSTOM1)
	if AmIFloored and nobounce
		player.bouncygroundpounding = false
	end
	
	// nerf setup
	// nerfs are always enabled when having the flag
	
	player.bouncematchnerfs = ps_matchnerfs.value
	player.bouncesquished = ps_squishedbouncy.value
	if player.gotflag
		player.bouncematchnerfs = 1
	end

	// can we fit?
	// pretty sure this is unused rn tho

	local icanfit = player.mo.ceilingz <= player.mo.floorz + 32*FRACUNIT
	if player.mo.eflags & MFE_VERTICALFLIP
		icanfit = player.mo.floorz >= player.mo.ceilingz + 32*FRACUNIT
	end
	
	// no landing
	// triggered on exit or on sugoi hud
	if player.exiting
	or player.bouncesugoiui
		player.bouncelandtimer = 0
	end
	
	if player.powers[pw_carry] == CR_ROPEHANG
	or player.powers[pw_carry] == CR_MINECART
	or player.powers[pw_carry] == CR_PLAYER
	or player.powers[pw_carry] == CR_ROLLOUT
	or player.powers[pw_carry] == CR_ZOOMTUBE
	or player.powers[pw_carry] == CR_BRAKGOOP
	or player.powers[pw_carry] == CR_MACESPIN
		// if we're hanging on acz ropes, on a minecart, being carried by tails, or on a rollout rock
		// or something else i forgot to comment but included up in that spaghetti code
		// we reset thokcount, because we jumped out or smth
		player.bouncethokcount = 0
	end

	// THE BIG GUNS.
	// the code that handles bouncing
	// we bounce every time we land the ground,
	// unless we're in the pain state (disables groundpound),
	// we're holding custom 1 and allat from before,
	// we're in stasis/fullstasis,
	// we're exiting,
	// we're in pain (prob the same as being in pain state),
	// we're waiting,
	// and if we're not spindashing
	// if we do that, the bounce works
	// and a buncha other ingame stuff happens but if you're datamining this you ought to know what it does just from gfz1

	if player.mo.state == S_PLAY_PAIN
		player.bouncygroundpounding = 0
		//if (P_IsObjectOnGround(player.mo))
		if AmIFloored
		and not (player.pflags & PF_STASIS)
		and not (player.pflags & PF_FULLSTASIS)
		and player.powers[pw_nocontrol] <= 0
		and not (player.exiting)
		and not (P_PlayerInPain(player))
		and player.cmd.buttons & BT_JUMP
			player.pflags = $|PF_STARTJUMP
			P_SetObjectMomZ(player.mo, (39*FRACUNIT)/4, false)
			S_StartSound(player.mo, sfx_jump)
			player.pflags = $ & ~PF_SPINNING
			player.pflags = $ & ~PF_THOKKED
			player.pflags = $|PF_JUMPED
			player.mo.state = S_PLAY_SPRING
		end
	else
		//if (P_IsObjectOnGround(player.mo) or (player.mo.eflags & MFE_JUSTHITFLOOR))
		if AmIFloored
		and not (player.pflags & PF_STASIS) // no stasis
		and not (player.pflags & PF_FULLSTASIS) // no stasis
		and player.powers[pw_nocontrol] <= 0 // no nocontrol
		and not player.powers[pw_justsprung] // not after springing either
		and not (player.exiting) // not while exiting
		and not (P_PlayerInPain(player)) // not while hurting
		and not player.bouncyimwaiting // and not while waiting, which is unused
		
		// sugoi stuff
		and not (player.bouncesugoiui) // not in sugoi ui
		
		// fang heist
		and not player.bouncyfangheistexiting
		
		//and not (P_PlayerCanEnterSpinGaps(player) and icanfit) // may remove this due to mod compat issues/bugginess
		and not (player.pflags & PF_STARTDASH)
		and not nobounce // and player.bouncespinbouncecount <= 0
			local donerfs = (gametyperules & GTR_RINGSLINGER and player.bouncematchnerfs)
			if player.mo.skin == "picoyonic"
				donerfs = 1
			end
			if donerfs
				if (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
					if player.bouncygroundpounding
						player.bounceheight = 17*FRACUNIT
					else
						player.bounceheight = 12*FRACUNIT
					end
				else
					if player.bouncygroundpounding
						player.bounceheight = 15*FRACUNIT
					else
						player.bounceheight = 12*FRACUNIT
					end
				end
			else
				if player.powers[pw_super] >= 1
					if player.bouncygroundpounding
						player.bounceheight = 35*FRACUNIT
					else
						player.bounceheight = 20*FRACUNIT
					end
				elseif (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
					if player.bouncygroundpounding
						player.bounceheight = 25*FRACUNIT
					else
						player.bounceheight = (31/2)*FRACUNIT
					end
				else
					if player.bouncygroundpounding
						player.bounceheight = 20*FRACUNIT
					else
						player.bounceheight = 15*FRACUNIT
					end
				end
				
				if player.bouncygroundpounding
					player.ilanded = 1
					if (player.powers[pw_shield] & SH_NOSTACK) == SH_ARMAGEDDON
						P_BlackOw(player)
					end
					if player.powers[pw_super] >= 1
						S_StartSound(player.mo, sfx_s3k49)
						P_StartQuake(16*FRACUNIT, 10, {player.mo.x + player.mo.momx, player.mo.y + player.mo.momy, player.mo.z + player.mo.momz}, 768*FRACUNIT)
						//P_StartQuake(16*FRACUNIT, 10)
					end
				end
			end
			
			local bounceheight = player.bounceheight
			if player.mo.eflags & MFE_UNDERWATER
				bounceheight = FixedMul($, FixedDiv(117, 200))
			end
			
			local bouncesound = sfx_s3k44
			if PS.legacysupport
				bouncesound = sfx_20bnc
			end
			if mariomode
				bouncesound = sfx_mario1
			end
			local bouncemom = player.mo.bouncemom
			if player.bouncygroundpounding
				bouncemom = min(60*FRACUNIT, player.mo.bouncemom*3/6) // small nerf for groundpounders to prevent 
			end
			if player.mo.eflags & MFE_UNDERWATER
				bouncemom = FixedMul($, FixedDiv(117, 200))
			end
			
			if player.cmd.buttons & BT_JUMP
			and not (gametyperules & GTR_RINGSLINGER and player.bouncematchnerfs)
				P_SetObjectMomZ(player.mo, max(abs(bouncemom), bounceheight), false)
			else
				P_SetObjectMomZ(player.mo, bounceheight, false)
			end
			/*
			player.pflags = $|PF_STARTJUMP
			if player.cmd.buttons & BT_JUMP // undo startjump nonsense... we want the FULL bounce
				player.mo.momz = $
			else
				player.mo.momz = $*2
			end
			*/
			player.bouncethokcount = 0
			if player.bouncematchnerfs
			or gametyperules & GTR_TAG
				S_StartSound(player.mo, bouncesound)
			else
				S_StartSound(player.mo, bouncesound, player)
			end
			if (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
				S_StartSound(player.mo, sfx_wdjump)
			end
			if player.bouncespinbouncecount <= 0
				player.pflags = $ & ~PF_SPINNING
			end
			player.mo.state = S_PLAY_ROLL
			player.pflags = $|PF_JUMPED
			if player.bouncespinbouncecount > 0
				player.bouncespinbouncecount = $ - 1
			end
			player.bouncygroundpounding = false
		end
	end


	/*
	// Thanks, A'Dilla, for finding this insane bug!
	if icanfit // if we're in a funny ceiling
	and (P_IsObjectOnGround(player.mo) or player.mo.state == S_PLAY_WALK) // and we're grounded... or walking
		player.mo.state = S_PLAY_ROLL // roll, as softlock prevention
		if player.mo.state != S_PLAY_ROLL
		and player.mo.state != S_PLAY_JUMP
			P_Thrust(player.mo, player.mo.angle, 1*FRACUNIT)
		end
	end
	
	if player.mo.state == S_PLAY_RUN -- if we run
		player.mo.state = S_PLAY_ROLL -- roll because bouncy can't run normally
	end
	*/
	-- if i ever wanna implement no spin tunnel bouncing,
	-- readd this for extra softlock prevention...????
	
	local groundpoundspeed = -2*FRACUNIT
	if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
		groundpoundspeed = -(9/2)*FRACUNIT
	end
	if player.powers[pw_super] >= 1
		groundpoundspeed = $*2
	end
	if player.mo.eflags & MFE_UNDERWATER
		groundpoundspeed = FixedMul($, FixedDiv(117, 200))
	end
	
	if player.bouncygroundpounding
		P_SetObjectMomZ(player.mo, groundpoundspeed, true)
		if player.bouncyfangheist
		and player.cmd.buttons & BT_SPIN
			//player.heist.attack_time = G+1 // G was in the code idk what it meant, but keeping it at 1 will make it stop when groundpounding ends probably
		end
	end
	if player.bouncespinbouncecount > 0
		player.pflags = $|PF_SPINNING
	end
	if (player.pflags & PF_STARTDASH)
		player.bouncespinbouncecount = 4
	end
	if player.bouncypseudosuper
		if player.rings > 0
			player.powers[pw_invulnerability] = 1
		end
		
		player.bounceringcooldown = $ - 1
		
		if player.bounceringcooldown == 0
			player.rings = $ - 1
			player.bounceringcooldown = TICRATE
		end
	end
	if player.powers[pw_carry] == CR_ROPEHANG // we hanging on a rope?
	or player.powers[pw_carry] == CR_MACESPIN // we in a cez spinny thing?
	or player.powers[pw_carry] == CR_ZOOMTUBE // we zooming through tubes?
	or player.powers[pw_carry] == CR_FAN // we fanning?
	or player.powers[pw_carry] == CR_PLAYER // we tails carry?
	or player.powers[pw_carry] == CR_MINECART // we in a cart?
	or player.exiting // we exiting a level?
		player.bouncygroundpounding = 0 // no groundpound.
	end

	// random stuff post code stuff
	// like the waiting disabling landtimer and whatever

	if AmIFloored and player.bounceimwaiting
		player.bouncygroundpounding = false
		if player.speed < FRACUNIT/2
			player.bouncelandtimer = 0
			if not player.bouncywaitset
				player.bouncywaitset = 1
				player.pflags = $ & ~PF_SPINNING
				player.pflags = $ & ~PF_THOKKED
				/*
				player.mo.state = S_PLAY_STND
				player.mo.tics = (3*TICRATE)-3
				CONS_Printf(player, "hi :)")
				//player.spritexscale = FRACUNIT
				//player.spriteyscale = FRACUNIT
				*/
			end
		end
	end	
	// waiting
	
	if player.powers[pw_super] >= 1 // roaring super
		//leveltime
		// This is basically how people do it on Scratch
		// like, the kids platform
		// if it doesn't work im gonna scream
		if (leveltime % 2 == 0)
			local knightghost = P_SpawnGhostMobj(player.mo)
			knightghost.frame = player.mo.frame
			knightghost.imbouncy = true
			knightghost.fuse = 12
			P_InstaThrust(knightghost, player.mo.angle+ANGLE_180, 12*player.mo.scale)
		end
	end
	
	if player.powers[pw_carry] == CR_ROLLOUT
	and player.mo.tracer and player.mo.tracer.valid
		local imonwater = player.mo.tracer.z <= player.mo.tracer.watertop
		if player.mo.tracer.eflags & MFE_VERTICALFLIP
			imonwater = player.mo.tracer.z >= player.mo.tracer.waterbottom
		end
		local IsMyTracerFloored = (P_IsObjectOnGround(player.mo.tracer) or player.mo.tracer.eflags & MFE_JUSTHITFLOOR or player.mo.tracer.floorz == player.mo.tracer.z or imonwater)
		if player.mo.tracer.eflags & MFE_VERTICALFLIP
			IsMyTracerFloored = (P_IsObjectOnGround(player.mo.tracer) or player.mo.tracer.eflags & MFE_JUSTHITFLOOR or player.mo.tracer.ceilingz == player.mo.tracer.z or imonwater)
		end
		
		player.mo.tracer.whosbouncysonic = player.mo
		
		local ballgroundpoundspeed = -(3/2)*FRACUNIT
		if (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
		or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
			ballgroundpoundspeed = -(9/2)*FRACUNIT
		end
		if player.powers[pw_super] >= 1
			ballgroundpoundspeed = $*2
		end
		
		if player.bouncygroundpounding
			P_SetObjectMomZ(player.mo.tracer, ballgroundpoundspeed, true)
			if IsMyTracerFloored
				player.mo.state = S_PLAY_STND
				player.bouncygroundpounding = false
				if player.powers[pw_super]
					P_SetObjectMomZ(player.mo.tracer, 14*FRACUNIT)
				else
					P_SetObjectMomZ(player.mo.tracer, 10*FRACUNIT)
				end
			end
		end
	end
	
	
	
end) // the largest script's done...

addHook("MobjMoveCollide", function(nom, mov)
	if not (nom and nom.valid) return end
	if not (mov and mov.valid) return end
	if not (mov.flags & MF_SPRING) return end
	
	if nom.z + nom.height < mov.z or mov.z + mov.height < nom.z then return end
	
	if nom.whosbouncysonic
	and nom.whosbouncysonic.valid
			nom.whosbouncysonic.player.bouncygroundpounding = false
		nom.whosbouncysonic.state = S_PLAY_STND
	end
end, MT_ROLLOUTROCK)

addHook("MobjThinker", function(mo)
if not (mo and mo.valid) return end
if not mo.imbouncy return end

	
	
	/*
	if mo.fuse > 0
		if (((mo.frame & FF_TRANSMASK) >> FF_TRANSSHIFT) < (NUMTRANSMAPS-1) - mo.fuse*3 / 2)
		and (leveltime % 2 == 0)
			mo.frame = (mo.frame & ~FF_TRANSMASK) | (((NUMTRANSMAPS-1) - mo.fuse*3 / 2) << FF_TRANSSHIFT)
		end
	end
	*/
	// fades waaayyyy slower

end, MT_GHOST)

addHook("JumpSpinSpecial", function(player)
	//if player.mo.skin != "bouncesonic"
	if not CheckBouncySkin(player.mo)
	or P_IsObjectOnGround(player.mo)
	or P_PlayerInPain(player)
	or P_IsObjectInGoop(player.mo)
	or player.pflags & PF_THOKKED
	return end
	
	player.bouncygroundpounding = true
	player.pflags = $|PF_THOKKED
end)

addHook("SpinSpecial", function(player)
	if player and player.valid and player.mo and player.mo.valid and player.mo.skin == "bouncesonic"
		if player.powers[pw_carry] == CR_ROLLOUT
		and player.mo.tracer and player.mo.tracer.valid
			if P_PlayerInPain(player)
			or P_IsObjectOnGround(player.mo.tracer)
			or P_IsObjectInGoop(player.mo)
			or P_IsObjectInGoop(player.mo.tracer)
			or player.mo.eflags & MFE_UNDERWATER
			or player.mo.tracer.eflags & MFE_UNDERWATER
			or player.pflags & PF_THOKKED
			return end
			
			player.mo.state = S_PLAY_ROLL
			player.bouncygroundpounding = true
		end
	end
end)

addHook("JumpSpinSpecial", function(player)
	//if player.mo.skin != "bouncesonic"
	if not CheckBouncySkin(player.mo)
	or P_IsObjectOnGround(player.mo)
	or P_PlayerInPain(player)
	or P_IsObjectInGoop(player.mo)
	or player.pflags & PF_THOKKED
	return end
	
	player.bouncygroundpounding = true
	/*
		if player.powers[pw_shield] & SH_FORCE
			P_InstaThrust(player.mo, player.mo.angle, 0)
		end
	*/
	player.pflags = $|PF_THOKKED
end)

addHook("AbilitySpecial", function(player)
	//if player.mo.skin != "bouncesonic"
	if not CheckBouncySkin(player.mo)
		return 
	end
	if player.pflags&PF_THOKKED
		return true
	end
	local thokadd = 0
	if player.mo.skin == "picoyonic"
		thokadd = 1
	end
	local actionspd = FixedMul(player.mo.scale, player.actionspd)
	local secondspeed = (FixedMul(player.mo.scale, 20*FRACUNIT))
	local superspeed = (FixedMul(player.mo.scale, 30*FRACUNIT))
	if player.mo.eflags & MFE_UNDERWATER
		actionspd = $/2
		secondspeed = $/2
		superspeed = $/2
	end
	if player.powers[pw_super] >= 1
		actionspd = $ + superspeed
	end
	player.mo.state = S_PLAY_ROLL
	if (gametyperules & GTR_RINGSLINGER and player.bouncematchnerfs)
	or player.powers[pw_super] >= 1
		P_InstaThrust(player.mo, player.mo.angle, actionspd)
	elseif player.bouncethokcount <= 0 + thokadd
		P_InstaThrust(player.mo, player.mo.angle, actionspd)
	elseif player.bouncethokcount >= 1 + thokadd
		//P_InstaThrust(player.mo, player.mo.angle, actionspd)
		P_InstaThrust(player.mo, player.mo.angle, actionspd + secondspeed)
	end
	P_SpawnThokMobj(player)
	if PS.legacysupport
		S_StartSound(player.mo, sfx_20thok)
	else
		S_StartSound(player.mo, sfx_thok)
	end
	player.bouncespinbouncecount = 0
	player.pflags = $ & ~PF_SPINNING
	
	if player.bouncethokcount <= 0 + thokadd
	or player.powers[pw_super] >= 1
		player.bouncethokcount = $ + 1
	elseif (gametyperules & GTR_RINGSLINGER and player.bouncematchnerfs)
		player.pflags = $|PF_THOKKED
	else
	if (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_THUNDERCOIN
		P_SetObjectMomZ(player.mo, ((39*FRACUNIT)/4)*2)
		P_DoJumpShield(player)
		player.pflags = $|PF_SHIELDABILITY
	end
		player.pflags = $|PF_THOKKED 
	end
	
	return true
end)

// so much source code :sob:
addHook("PlayerThink", function(player)
	if player.mo and player.mo.valid
	and (player.mo.skin == "bouncesonic" or player.mo.skin == "vvvsonic")
		if (player.cmd.buttons & BT_JUMP)
			if player.powers[pw_carry] == CR_ROLLOUT
				player.mo.state = S_PLAY_SPRING
				P_SetObjectMomZ(player.mo, 9*FRACUNIT, false)
				if player.mo.tracer and player.mo.tracer.valid
					if (P_MobjFlip(player.mo.tracer)*player.mo.tracer.momz > 0)
						player.mo.momz = $ + player.mo.tracer.momz
					end
					if not P_IsObjectOnGround(player.mo.tracer)
						P_SetObjectMomZ(player.mo.tracer, -9*FRACUNIT, true)
					end
					if (player.mo.tracer.eflags & MFE_VERTICALFLIP)
						player.mo.tracer.momz = $-1
					else
						player.mo.tracer.momz = $+1
					end
					player.mo.tracer.flags = $|MF_PUSHABLE
					player.powers[pw_carry] = CR_NONE
					player.mo.tracer.target = nil
					player.mo.tracer = nil
				end
			elseif player.powers[pw_carry] == CR_PTERABYTE
				S_StartSound(player.mo, sfx_s3kd7s)
				player.mo.tracer.cusval = $ + 10 // attempting to break free
				player.mo.tracer.watertop = PS.Random_Range(-player.mo.tracer.cusval, player.mo.tracer.cusval) << (FRACBITS - 1)
				player.mo.tracer.waterbottom = PS.Random_Range(-player.mo.tracer.cusval, player.mo.tracer.cusval) << (FRACBITS - 1)
				player.mo.tracer.cvmem = PS.Random_Range(-player.mo.tracer.cusval, player.mo.tracer.cusval) << (FRACBITS - 1)
			elseif player.powers[pw_carry] == CR_ROPEHANG
					P_SetObjectMomZ(player.mo, 12*FRACUNIT, false)
					player.powers[pw_carry] = CR_NONE
					player.mo.tracer = nil
					player.mo.state = S_PLAY_ROLL
					player.pflags = $|PF_JUMPED
					S_StartSound(player.mo, sfx_jump)
			elseif player.powers[pw_carry] == CR_PLAYER
				if (player.cmd.buttons & BT_USE)
				and player.mo.skin == "bouncesonic"
					P_SetObjectMomZ(player.mo, -16*FRACUNIT, false)
					player.powers[pw_carry] = CR_NONE
					player.mo.tracer = nil
					player.mo.state = S_PLAY_ROLL
					player.pflags = $|PF_JUMPED
					player.pflags = $|PF_THOKKED
					player.bouncygroundpounding = true
					S_StartSound(player.mo, sfx_s3k51)
				else
					P_SetObjectMomZ(player.mo, 9*FRACUNIT, false)
					player.powers[pw_carry] = CR_NONE
					player.mo.tracer = nil
					player.mo.state = S_PLAY_ROLL
					player.pflags = $|PF_JUMPED
					S_StartSound(player.mo, sfx_jump)
				end
			end
		end
		if player.mo.tracer and player.mo.skin == "bouncesonic"
			local imonwater = player.mo.tracer.z <= player.mo.tracer.watertop
			if player.mo.tracer.eflags & MFE_VERTICALFLIP
				imonwater = player.mo.tracer.z >= player.mo.tracer.waterbottom
			end
			if (P_IsObjectOnGround(player.mo.tracer) or imonwater)
			and player.powers[pw_carry] == CR_ROLLOUT
				P_SetObjectMomZ(player.mo.tracer, 6*FRACUNIT, true)
			end
		end
	end
end)

addHook("ShieldSpecial", function(player)
	if player.mo.skin != "bouncesonic"
	and player.mo.skin != "picoyonic"
		return 
	end
	
	if player.mo.skin == "picoyonic"
	and not player.becomebouncysonic
		return
	end
	
	if (player.powers[pw_shield] & SH_NOSTACK) == SH_ATTRACT
		if player.homing == 0
			player.bouncygroundpounding = true
		end
		return false
	end
	if (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_ARMAGEDDON
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_BUBBLEWRAP
	return true end

	if player.powers[pw_shield] & SH_FORCE
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_THUNDERCOIN
	or (player.powers[pw_shield] & SH_NOSTACK) == SH_ELEMENTAL
		player.bouncygroundpounding = true
		if player.powers[pw_shield] & SH_FORCE
			P_SetObjectMomZ(player.mo, -2*FRACUNIT, true)
		end
		if (player.powers[pw_shield] & SH_NOSTACK) == SH_THUNDERCOIN
			P_SetObjectMomZ(player.mo, ((39*FRACUNIT)/4)*2, false) -- jump formula - jumpfactor's multiplied by this, and we keep it a
		end
	return false end
end)

/*
addHook("MobjMoveCollide", function(tm, ntm)
	if not tm return end
	if not ntm return end
	if not tm.valid return end
	if not ntm.valid return end
	if not tm.player return end
	if tm.skin != "bouncesonic" return end
    if tm.z + tm.height < ntm.z - FRACUNIT or ntm.z + ntm.height < tm.z - FRACUNIT then return end

	if (tm.player.pflags & PF_SPINNING or tm.player.pflags & PF_JUMPED)
		if tm.player.bouncygroundpounding
		if ntm.flags & MF_ENEMY
		or ntm.flags & MF_SPRING
				tm.player.bouncygroundpounding = false
			end
		end
	end
end, MT_PLAYER)
*/

addHook("PlayerSpawn", function(player)
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin != "bouncesonic"
		return 
	end
	
	player.bouncresettable = 0
	
	if gamemap == nil // why the hell did i decide to do this???
	return end
	player.bouncypseudosuper = 0
	// vanilla brak
	// and trz finale
	if (gamemap==27)
	and (mapheaderinfo[gamemap].lvlttl == "Black Core" or mapheaderinfo[gamemap].lvlttl == "Finale")
		player.bouncypseudosuper = 1
	end
	// true arena brak
	if (gamemap==785)
	and mapheaderinfo[gamemap].lvlttl == "Brak Eggman"
		player.bouncypseudosuper = 1
	end
	// true arena egg animus
	if (gamemap==786)
	and mapheaderinfo[gamemap].lvlttl == "Egg Animus"
		player.bouncypseudosuper = 1
	end
	// emerald quest too
	if (gamemap==261)
	and mapheaderinfo[gamemap].lvlttl == "Cobalt Core"
		player.bouncypseudosuper = 1
	end
	player.bouncywaitset = 0
	player.bouncewaittimer = 0
	if player.bouncypseudosuper
		//P_PlayJingleMusic(player, "BONKNI", 0, true, JT_SUPER)
		S_ChangeMusic("BONKNI", true, player)
		player.rings = 250
		player.mo.state = S_PLAY_SUPER_TRANS1
		player.mo.eflags = $|MFE_FORCESUPER
	end
end)

// fang heist groundpound support
// makes groundpounding ONLY attack players
// mostly for badnik bounce support
addHook("MobjMoveCollide", function(mover, notmover)
	// redundant, but still useful, check if we exist and are a player
	if not (mover and mover.valid and mover.player) return end
	// we only want player to player collisions, so if our mobj has no player data...
	if not (notmover and notmover.valid and notmover.player) return end
	// then we don't do anything.
	if mover.skin != "bouncysonic" return end
	// only do it if we're bouncy, btw!

	// juicy stuff now, squad, it's the attack itself!
	// originally, this would've been placed in that big player thinker with the groundpound code.
	// but it would also hit badniks, and we want badnik bouncing.
	// so, there's that.

	if mover.player.bouncyfangheist
	and mover.player.bouncygroundpounding
	and mover.player.cmd.buttons & BT_SPIN
	and mover.player.heist.attack_cooldown <= 0
//	and mover.player.cmd.buttons & BT_SPIN // remove maybe?
		mover.player.heist.attack_time = G+1 // G+1
		mover.player.heist.attack_cooldown = TICRATE
	end
end, MT_PLAYER)

-- may be replaced with a step code variant
addHook("PlayerThink", function(player)

	-- If the player JUST became super:
	if player.powers[pw_super] == 1
	and player.mo.skin == "bouncesonic" then
		-- Change the music to lump MUSIC, and set it as looping
		-- (Only do it for the current player)
		S_ChangeMusic("BONKNI", true, player)
		//P_PlayJingleMusic(player, "BONKNI", 0, true, JT_SUPER)
	end
end)





