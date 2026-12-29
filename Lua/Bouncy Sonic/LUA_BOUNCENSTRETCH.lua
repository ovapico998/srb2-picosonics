local function CheckBouncySkin(mo)
	if mo.skin == "bouncesonic"
	or (mo.skin == "picoyonic" and mo.player.becomebouncysonic)
		return true
	end
	return false
end

local function stretchin(p, reset)
	if p.jt == nil then
		p.jt = 0
		p.jp = false
		p.sp = false
		p.tk = false
		p.tr = false
	end
	if reset == nil then
		reset = false
	end
	
	p.bouncresettable = 1
	
	if p.jt > 0 then
		p.jt = p.jt - 1
	end
	if p.jt < 0 then
		p.jt = p.jt + 1
	end
	
	if p.mo.momz < 1 then
		p.jp = false
	end
	if p.mo.state != S_PLAY_CLIMB and p.mo.eflags != p.mo.eflags | MFE_GOOWATER then
		if p.mo.momz > 0 and p.jp == false and p.mo.state != S_PLAY_FLY and p.mo.state != S_PLAY_SWIM and p.mo.state != S_PLAY_FLY_TIRED and p.mo.state != S_PLAY_WALK and p.mo.state != S_PLAY_RUN and p.mo.state != S_PLAY_WALK and p.mo.state != S_PLAY_BOUNCE_LANDING then
			p.jp = true
			p.jt = 5
		end
		if p.mo.momz > 0 and p.jt < 0 and p.mo.state != S_PLAY_FLY and p.mo.state != S_PLAY_SWIM and p.mo.state != S_PLAY_FLY_TIRED and p.mo.state != S_PLAY_WALK and p.mo.state != S_PLAY_RUN and p.mo.state != S_PLAY_WALK and p.mo.state != S_PLAY_BOUNCE_LANDING then
			p.jp = true
			p.jt = 5
		end
	elseif p.mo.eflags == p.mo.eflags | MFE_GOOWATER
		p.jp = true
	end
	if p.mo.state == S_PLAY_BOUNCE_LANDING then
		p.jt = -5
	end
	/*
	if p.pflags != p.pflags | PF_SPINNING or p.pflags == p.pflags | PF_JUMPED then
		p.sp = false
	end
	if p.pflags == p.pflags | PF_SPINNING and p.pflags != p.pflags | PF_JUMPED and p.sp == false and p.jt < 1 then
		p.sp = true
		p.jt = -5
	end
	*/
	/*
	if p.pflags != p.pflags | PF_THOKKED then
		p.tk = false
	end
	if p.pflags == p.pflags | PF_THOKKED and p.tk == false then
		p.tk = true
		p.jt = 5
	end
	if p.mo.state != S_PLAY_FLY_TIRED then
		p.tr = false
	end
	if p.mo.state == S_PLAY_FLY_TIRED and p.tr == false then
		p.tr = true
		p.jt = 5
	end
	*/ -- this is for like thokking and stuff we don't need it too much
	// also tails
	// we aren't tails
	
	local illstretch = p.mo.momz < 0
	if p.mo.eflags & MFE_VERTICALFLIP
		illstretch = p.mo.momz > 0
	end
	
	if illstretch
	and p.mo.state == S_PLAY_ROLL
		if p.bouncygroundpounding
			p.jp = true
			p.jt = min(15/2, abs((p.mo.momz/FRACUNIT)/4))
		else
			p.jp = true
			p.jt = min(9/2, abs((p.mo.momz/FRACUNIT)/6))
		end
	end
	if p.bouncelandtimer > 0
	and not (p.mo.state == S_PLAY_PAIN)
		p.tk = true
		if p.bouncesquished
			p.jt = -5/2
		else
			p.jt = -5
		end
	end
		
	p.maths = p.jt*FRACUNIT
	p.maths = p.maths / 10
	if p.bouncesquished
		p.mo.spriteyscale = p.maths + (FRACUNIT/2)
	else
		p.mo.spriteyscale = p.maths + FRACUNIT
	end
	
	p.maths = p.jt*p.spinheight
	if p.mo.state != S_PLAY_ROLL then
		p.maths = p.jt*p.height
	end
	p.maths = p.maths / 20
	p.mo.spriteyoffset = -1*p.maths
	if p.powers[pw_super] >= 1
		p.mo.spriteyoffset = -1*p.maths + 11/2*sin(FixedAngle(leveltime*FRACUNIT*4))
	end
	
	p.maths = p.jt*FRACUNIT
	p.maths = p.maths / 10
	p.maths = p.maths*-1
	p.mo.spritexscale = p.maths + FRACUNIT
end

local function resetstretch(p)
	if p.jt == nil then
		p.jt = 0
		p.jp = false
		p.sp = false
		p.tk = false
		p.tr = false
	end
	if p.jt > 0 then
		p.jt = p.jt - 1
	end
	if p.jt < 0 then
		p.jt = p.jt + 1
	end
	if p.mo.momz < 1 then
		p.jp = false
	end
	
	// don't do anything - we reset our stretch manually
	
	p.maths = p.jt*FRACUNIT
	p.maths = p.maths / 10

	if p.bouncesquished
		p.mo.spriteyscale = p.maths + (FRACUNIT/2)
	else
		p.mo.spriteyscale = p.maths + FRACUNIT
	end
	
	p.maths = p.jt*p.spinheight
	if p.mo.state != S_PLAY_ROLL then
		p.maths = p.jt*p.height
	end
	p.maths = p.maths / 20
	p.mo.spriteyoffset = -1*p.maths
	if p.powers[pw_super] >= 1
		p.mo.spriteyoffset = -1*p.maths + 11/2*sin(FixedAngle(leveltime*FRACUNIT*4))
	end
	
	p.maths = p.jt*FRACUNIT
	p.maths = p.maths / 10
	p.maths = p.maths*-1
	p.mo.spritexscale = p.maths + FRACUNIT
end

addHook("PlayerThink", function(p)
	if not (p.mo and p.mo.valid) return end
	if not (p and p.valid) return end
	//if p.mo.skin != "bouncesonic" return end
	if not CheckBouncySkin(p.mo) return end
	if p.powers[pw_carry] == CR_NIGHTSMODE or p.powers[pw_carry] == CR_NIGHTSFALL
	or p.powers[pw_carry] == CR_ZOOMTUBE or p.powers[pw_carry] == CR_MACESPIN or p.powers[pw_carry] == CR_ROPEHANG return resetstretch(p) end
	//if p.imwaiting and P_IsObjectOnGround(p.mo) return end
	if ps_bouncesquashandstretch.value
		stretchin(p)
	elseif p.bouncresettable
		resetstretch(p)
	end
end)

// reset
addHook("PlayerThink", function(p)
	if not (p.mo and p.mo.valid) return end
	if not (p and p.valid) return end
	if p.mo.skin != "picoyonic" return end
	if p.becomebouncysonic return end
	if p.powers[pw_carry] == CR_NIGHTSMODE or p.powers[pw_carry] == CR_NIGHTSFALL
	or p.powers[pw_carry] == CR_ZOOMTUBE or p.powers[pw_carry] == CR_MACESPIN or p.powers[pw_carry] == CR_ROPEHANG return resetstretch(p) end
	resetstretch(p)
end)

// replace with mobjdeath if needed... or copy
addHook("MobjDamage", function(mo, infl, src, dmg)
	if not (mo and mo.valid) return end
	if not (infl and infl.valid and infl.player) return end
	if not (src and src.valid) return end
	if mo.flags | MF_ENEMY
	or mo.flags | MF_MONITOR
	or mo.flags | MF_BOSS
		//if infl.skin == "bouncesonic"
		if CheckBouncySkin(infl)
		and infl.state == S_PLAY_ROLL
		and infl.player.imfalling
			infl.player.bouncygroundpounding = 0
			infl.player.bouncelandtimer = 5
		end
	end
end)

addHook("MobjDeath", function(mo, infl, src, dmg)
	if not (mo and mo.valid) return end
	if not (infl and infl.valid and infl.player) return end
	if not (src and src.valid) return end
	if mo.flags | MF_MONITOR
		//if infl.skin == "bouncesonic"
		if CheckBouncySkin(infl)
		and infl.state == S_PLAY_ROLL
		and infl.player.imfalling
			infl.player.bouncygroundpounding = 0
			infl.player.bouncelandtimer = 5
		end
	end
end)

/*
local function tailsthink(mo)
	mo.spriteyscale = mo.tracer.spriteyscale
	mo.spritexscale = mo.tracer.spritexscale
	mo.spriteyoffset = mo.tracer.spriteyoffset
end
addHook("MobjThinker", tailsthink, MT_TAILSOVERLAY)
*/ -- bouncy isn't tails!