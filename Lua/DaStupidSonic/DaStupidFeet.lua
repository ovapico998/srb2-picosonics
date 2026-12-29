local PS = PicoSonics
local DSS = PS.DaStupidInfo

freeslot(
	// shoe sprites
	/*
	"SPR_DSSFOOT_STND",
	"SPR_DSSFOOT_WAIT",
	"SPR_DSSFOOT_WALK",
	"SPR_DSSFOOT_SPNG",
	"SPR_DSSFOOT_PAIN",
	"SPR_DSSFOOT_DEAD",
	"SPR_DSSFOOT_RUN",
	"SPR_DSSFOOT_EDGE",
	"SPR_DSSFOOT_RIDE",
	"SPR_DSSFOOT_SUPERTRANS",
	"SPR_DSSFOOT_FALL",
	"SPR_DSSFOOT_ROLL",
	"SPR_DSSFOOT_GASP",
	"SPR_DSSFOOT_SUPERRUN",
	"SPR_DSSFOOT_SUPERFLOAT",
	"SPR_DSSFOOT_SUPEREDGE",
	"SPR_DSSFOOT_SUPERGUARD",
	"SPR_DSSFOOT_SHIT",

	// shoe states
	"S_DSSSHOE_STND"
	*/
)

local function DoShoe(mo)
	if not (mo and mo.valid) return end
	if not (mo.target and mo.target.player) return end
	local color = SKINCOLOR_MAGENTA
	local player = mo.target.player
	local playermo = mo.target
	if playermo.skin == DSS.skinofchoice
		if not ps_dastupidpersonalization.value
			if player.skincolor == SKINCOLOR_PICODASMARTCOLOR
				color = SKINCOLOR_GOLDENROD
			elseif player.skincolor == SKINCOLOR_PICOCAPECODED
				color = SKINCOLOR_CHARTREUSE
			elseif player.skincolor == SKINCOLOR_PICODARKKNIGHT
			or player.skincolor == SKINCOLOR_PICODARKKNIGHTFIRE
			or player.skincolor == SKINCOLOR_PICOLIGHTCREATOR
			or player.skincolor == SKINCOLOR_PICOLIGHTCREATORFIRE
				color = playermo.color
			end
		elseif (ps_dastupidpersonalization.value and player.dastupidmajorversionnumber > 4)
			if player.skincolor == SKINCOLOR_PICODASMARTCOLOR
				color = SKINCOLOR_GOLDENROD
			elseif player.skincolor == SKINCOLOR_PICOCAPECODED
				color = SKINCOLOR_CHARTREUSE
			elseif (player.dastupidmajorversionnumber == 8 and player.dastupidminorversionnumber >= 2)
			and (player.skincolor == SKINCOLOR_ORANGE or player.skincolor == SKINCOLOR_PICOPERSIMMON)
				color = SKINCOLOR_BLUE
			elseif player.skincolor == SKINCOLOR_PICODARKKNIGHT
			or player.skincolor == SKINCOLOR_PICODARKKNIGHTFIRE
			or player.skincolor == SKINCOLOR_PICOLIGHTCREATOR
			or player.skincolor == SKINCOLOR_PICOLIGHTCREATORFIRE
				if player.dastupidmajorversionnumber < 6
					color = SKINCOLOR_MAGENTA
				else
					color = playermo.color
				end
			end
		else
			color = SKINCOLOR_PEPPER
		end
	elseif playermo.skin == "picojohnic"
		if player.skincolor == SKINCOLOR_PICODASMARTCOLOR // different dasmartsonic
			color = SKINCOLOR_GOLD
		elseif player.skincolor == SKINCOLOR_TANGERINE
		or player.skincolor == SKINCOLOR_APRICOT
		or player.skincolor == SKINCOLOR_PICOPERSIMMON // random color
			color = SKINCOLOR_NOBLE
		elseif player.skincolor == SKINCOLOR_PICODASTUPIDCOLOR
		or player.skincolor == SKINCOLOR_AQUA
		or player.skincolor == SKINCOLOR_TURQUOISE // a the fox
			color = SKINCOLOR_WAVE
		elseif player.skincolor == SKINCOLOR_GOLD
		or player.skincolor == SKINCOLOR_GOLDENROD // i the echidna (golden knuckles)
			color = SKINCOLOR_APPLE
		elseif player.skincolor == SKINCOLOR_ISLAND
		or player.skincolor == SKINCOLOR_SEAFOAM // shinyskink9185
			color = SKINCOLOR_COBALT
		elseif player.skincolor == SKINCOLOR_PICOCAPECODED // idek honestly maybe a e the hedgehog fang???
			color = SKINCOLOR_OLIVE
		elseif player.skincolor == SKINCOLOR_JADE // default + sonic, tails, knux
		or player.skincolor == SKINCOLOR_BLUE
		or player.skincolor == SKINCOLOR_ORANGE
		or player.skincolor == SKINCOLOR_RED
			color = SKINCOLOR_PEPPER
		elseif player.skincolor == SKINCOLOR_PEPPER // knux alt
			color = SKINCOLOR_RED
		elseif player.skincolor == SKINCOLOR_PICODARKKNIGHT
		or player.skincolor == SKINCOLOR_PICODARKKNIGHTFIRE
		or player.skincolor == SKINCOLOR_PICOLIGHTCREATOR
		or player.skincolor == SKINCOLOR_PICOLIGHTCREATORFIRE
			color = playermo.color
		else
			//color = ColorOpposite(player.skincolor)
			color = SKINCOLOR_CERULEAN
		end
	else
		color = SKINCOLOR_PEPPER
	end
	local imsuper = 0
	if player.powers[pw_super] >= 1
		imsuper = 1
	end
	if (player.solchar and player.solchar.istransformed)
		imsuper = 1
	end
	mo.color = color
	local globalsprite2 = playermo.sprite2 & ~FF_SPR2SUPER
	// sprite check
	mo.frame = playermo.frame
	if playermo.sprite ~= SPR_PLAY
		mo.sprite = SPR_NULL
	elseif playermo.sprite == SPR_PLAY
		if playermo.sprite2 == SPR2_STND
			mo.sprite = SPR_DSSFOOT_STND
		elseif playermo.sprite2 == SPR2_WAIT
			mo.sprite = SPR_DSSFOOT_WAIT
		elseif playermo.sprite2 == SPR2_WALK
			mo.sprite = SPR_DSSFOOT_WALK
		elseif playermo.sprite2 == SPR2_SPNG
		or  playermo.sprite2 == SPR2_SPNG|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_SPNG
		elseif globalsprite2 == SPR2_PAIN
			mo.sprite = SPR_DSSFOOT_PAIN
		elseif globalsprite2 == SPR2_DEAD
		or globalsprite2 == SPR2_DRWN
			mo.sprite = SPR_DSSFOOT_DEAD
		elseif playermo.sprite2 == SPR2_RUN_
			mo.sprite = SPR_DSSFOOT_RUN
		elseif playermo.sprite2 == SPR2_EDGE
			mo.sprite = SPR_DSSFOOT_EDGE
		elseif globalsprite2 == SPR2_RIDE
			mo.sprite = SPR_DSSFOOT_RIDE
		elseif playermo.sprite2 == SPR2_FALL
		or playermo.sprite2 == SPR2_FALL|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_FALL
		elseif globalsprite2 == SPR2_TRNS
			mo.sprite = SPR_DSSFOOT_SUPERTRANS
		elseif globalsprite2 == SPR2_ROLL
		or globalsprite2 == SPR2_JUMP
			mo.sprite = SPR_DSSFOOT_ROLL
		elseif globalsprite2 == SPR2_GASP
			mo.sprite = SPR_DSSFOOT_GASP
		elseif globalsprite2 == SPR2_SHIT
		or globalsprite2 == SPR2_OOF_
			mo.sprite = SPR_DSSFOOT_SHIT
		elseif playermo.sprite2 == SPR2_STND|FF_SPR2SUPER
		or playermo.sprite2 == SPR2_WALK|FF_SPR2SUPER
		or playermo.sprite2 == SPR2_FLT_|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_SUPERFLOAT
		elseif playermo.sprite2 == SPR2_RUN_|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_SUPERRUN
		elseif playermo.sprite2 == SPR2_EDGE|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_SUPEREDGE
		elseif playermo.sprite2 == SPR2_STUN|FF_SPR2SUPER
			mo.sprite = SPR_DSSFOOT_SUPERGUARD
		else
			mo.sprite = SPR_NULL
		end
	end
	if playermo and playermo.shoe
		playermo.shoe.flags2 = ($1 & ~MF2_DONTDRAW)|(playermo.flags2 & MF2_DONTDRAW)
	end
	mo.tics = -1
	mo.scale = playermo.scale
	mo.destscale = playermo.destscale
	mo.rollangle = playermo.rollangle
	mo.angle = playermo.angle
	P_SetOrigin(mo, playermo.x, playermo.y, playermo.z)
	P_SetObjectMomZ(mo, 0*FRACUNIT)
	//P_InstaThrust(mo, playermo.angle, 0*FRACUNIT)
end

local function ShoeReset(actor)
	actor.frame = 1 // set frame to 1 to prevent issues
	actor.tics = -1 // set tics to -1 because idk
	actor.state = S_DSSSHOE_STND // set state to the only state available... cool!
	if actor.target
		actor.target.shoe = nil // set shoes to nil because we aren't wearing a second pair
	end
end

function A_ShoeThink(actor)
	if not actor.target
		P_RemoveMobj(actor)
		return
	end
	if not actor.target.player
		P_RemoveMobj(actor)
		return
	end
	if actor.target.skin ~= DSS.skinofchoice
	and actor.target.skin ~= "picojohnic"
		ShoeReset(actor)
		P_RemoveMobj(actor)
		return
	end
	local p = actor.target.player
	
	if not p.mo P_RemoveMobj(actor) return end // spectator
	
	if p.powers[pw_carry] == CR_NIGHTSMODE
	or p.powers[pw_carry] == CR_NIGHTSFALL // nights?
		P_RemoveMobj(actor) // nuh uh.
		p.mo.shoe = nil
		return
	end
	
	// code
	DoShoe(actor)

end

addHook("PlayerThink", function(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end
	if player.mo.skin ~= DSS.skinofchoice
	and player.mo.skin ~= "picojohnic"
		return 
	end
	
	if not player.mo.shoe
		player.mo.shoe = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_OVERLAY)
		if player.mo.shoe and player.mo.shoe.valid
			player.mo.shoe.imastupidshoe = 1
			player.mo.shoe.target = player.mo
			player.mo.shoe.state = S_DSSSHOE_STND
			//S_StartSound(player.mo, sfx_emfind, player) // debug
		end
	end
end)

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.target and mo.target.valid) return end
	if not mo.imastupidshoe return end
	
	if mo.target.sprite ~= SPR_PLAY
		mo.sprite = SPR_NULL
	end
end, MT_OVERLAY)

local function IsAShoeSpriteHere()
	for player in players.iterate do
		if player and player.valid and player.mo and player.mo.valid
		and player.mo.shoe and player.mo.shoe.valid // if our shoe exists,
		and player.mo.shoe.imastupidshoe and player.mo.shoe.target == player.mo // and our shoe is a dss shoe, with a player target...
		and player.mo and player.mo.valid then // and the player exists, then...
			if player.mo.sprite ~= SPR_PLAY // if we're NOT using SPR_PLAY,
				player.mo.shoe.sprite = SPR_NULL // set ourselves to SPR_NULL, because we don't wanna mess up our sprites or whatever
			end
		end
	end
end

addHook("PostThinkFrame", IsAShoeSpriteHere)
addHook("PreThinkFrame", IsAShoeSpriteHere)
addHook("ThinkFrame", IsAShoeSpriteHere)

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.imastupidshoe) return end
	
	if not (mo.target and mo.target.valid) return end
	if not (mo.target.player and mo.target.player.valid) return end

	A_ShoeThink(mo)
end, MT_OVERLAY)

states[S_DSSSHOE_STND] = {SPR_DSSFOOT_STND, 0, -1, nil, 0,0, S_DSSSHOE_STND}