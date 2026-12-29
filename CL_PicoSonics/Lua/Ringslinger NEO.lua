local rs_loaded = false

local function safefreeslot(...)
	for _,slot in ipairs({...})
		if not rawget(_G, slot) freeslot(slot) end
	end
end

local function piercevisual(mo)
	if not (mo and mo.valid) return end
	if mo.pierce and leveltime%2
		local g = P_SpawnGhostMobj(mo)
		if g and g.valid
			g.color = SKINCOLOR_RED
			g.colorized = true
			g.destscale = $ * 2
		end
	end
end

safefreeslot(
	"MT_RSPICO_THROWNAUTOMATICFAST",
	"MT_RSPICO_THROWNEXPLODEAUTOMATIC",
	"S_THROWNEXPLODEAUTOMATIC",
	"SPR_AUTOEXPLODERING",
	"SPR_AUTOEXPLODEHOMINGRING",
	"SPR_AUTOHOMING"
	// hire me srb2thepast i fixed your sprites
) // freeslot rsneo stuff in the rsneo script! genius!

addHook("MobjThinker", piercevisual, MT_RSPICO_THROWNAUTOMATICFAST)

addHook("ThinkFrame", do
	if RingSlinger and not rs_loaded
		rs_loaded = true
		
		mobjinfo[MT_RSPICO_THROWNAUTOMATICFAST] = {
			spawnstate = S_THROWNAUTOMATIC1,
			deathstate = S_SPRK1,
			deathsound = sfx_rs_die,
			speed = 35*FRACUNIT,
			radius = 16*FRACUNIT,
			height = 32*FRACUNIT,
			flags = MF_NOBLOCKMAP|MF_MISSILE|MF_NOGRAVITY,
		}
		mobjinfo[MT_RSPICO_THROWNAUTOMATICFAST].name = "Automatic Ring (Fast)"
		
		mobjinfo[MT_RSPICO_THROWNEXPLODEAUTOMATIC] = {
			spawnstate = S_THROWNEXPLODEAUTOMATIC,
			deathstate = S_RINGEXPLODE,
			deathsound = sfx_rs_ex2,
			painchance = 96*FRACUNIT,
			speed = 65*FRACUNIT,
			radius = 16*FRACUNIT,
			height = 32*FRACUNIT,
			flags = MF_NOBLOCKMAP|MF_MISSILE|MF_NOGRAVITY,
		}
		mobjinfo[MT_RSPICO_THROWNEXPLODEAUTOMATIC].name = "Exploding Ring"
		states[S_THROWNEXPLODEAUTOMATIC] =	{SPR_AUTOEXPLODERING,	A|FF_ANIMATE,	7,	nil,	6,	1,	S_THROWNEXPLODEAUTOMATIC}
		
		
		RingSlinger.AddWeapon({
			name = "Molotov",--Weapon name
			viewsprite = "NBOMA0",--”Viewmodel”
			hudsprite = "MLTVIND",--Hud icon (will come up with a new one later trust)
			//mt = MT_BOMBSONICMOLOTOV,--Thrown object
			mt = MT_PICOMOLOTOVNEO,--Thrown object
			sound = sfx_rs_bom,--Throw sound effect
			scale = FRACUNIT,--Object and viewmodel scale
			viewoffset = -20*FRACUNIT,--Viewmodel vertical offset
			auto = false,--Used for automatic ring’s autofire
			delay = 12,--Delay between shots in tics (mainhand)
			shake = 5,--Screenshake when thrown
			cost = 10--Ammo cost per shot
		})
		mobjinfo[MT_BOMBSONICMOLOTOV].name = "Molotov"
		mobjinfo[MT_PICOMOLOTOVNEO].name = "Molotov"
		
		RingSlinger.AddWeapon({
			name = "NormalFast",
			hudsprite = "RINGIND",
			viewsprite = "TRNGD0V0",
			viewoffset = 5*FRACUNIT,
			delay = 3,
			cost = 3
		})
		
		RingSlinger.AddWeapon({
			name = "PicoGiga",
			hudsprite = "GIGAIND",
			viewsprite = "TRNGD0V0",
			mt = MT_RS_MEGASHOT,
			sound = sfx_rs_pmg,
			viewoffset = 65*FRACUNIT,
			scale = FRACUNIT*2,
			delay = 11,
			cost = 8
		})
		
		RingSlinger.AddWeapon({
			name = "GoofyExplosion",
			viewsprite = "RNGED0",
			hudsprite = "BOMBIND",
			mt = MT_RS_THROWNEXPLOSION,
			flags2 = MF2_EXPLOSION,
			sound = sfx_gofexp,
			delay = 24,
			shake = 2,
			cost = 5
		})

		RingSlinger.AddWeapon({
			name = "AutoExplosion",
			viewsprite = "RNGAD0",
			hudsprite = "EATOIND",
			mt = MT_RSPICO_THROWNEXPLODEAUTOMATIC,
			flags2 = MF2_EXPLOSION,
			sound = sfx_rs_exp,
			auto = true,
			delay = 15,
			shake = 3,
			cost = 2
		})
		
		local ring = function(x,y,z,scale,angle)
			local th = P_SpawnMobj(x, y, z, MT_THOK)
			if th and th.valid
				th.angle = angle + ANGLE_90
				th.spriteyoffset = -20*FRACUNIT
				th.sprite = SPR_STAB
				th.frame = FF_PAPERSPRITE|TR_TRANS80
				th.color = SKINCOLOR_WHITE
				th.blendmode = AST_ADD
				th.colorized = true
				th.scale = scale
				th.destscale = th.scale*6
				th.scalespeed = $ * 2
				th.tics = 6
			end
		end

		RingSlinger.AddWeapon({
			name = "GoofyRail",
			viewsprite = "RNGRD0",
			hudsprite = "RAILIND",
			scale = FRACUNIT*6/5,
			delay = 54,
			cost = 11,
			shake = 8,
			slingfunc = function(mo, weapon)
				local player = mo.player
				S_StartSound(mo, sfx_gofrai)
				S_StartSoundAtVolume(mo, sfx_cdfm16, 60)
				local rail = P_SPMAngle(mo, MT_RS_RAILSHOT, mo.angle, 1, MF2_DONTDRAW)
				
				if rail and rail.valid
					local range = 49
					if mo.ringslinger.powers[RSPOWER_POWERTOSS]
						range = $ * 3/2
					end
					if mo.ringslinger.powers[RSPOWER_PIERCE]
						rail.pierce = true
					end
					for i = 0, range
						if i % 2 == 0
							local spark = P_SpawnMobj(rail.x, rail.y, rail.z, MT_SPARK)
							if spark and spark.valid
								if i % 3 == 0
									spark.color = player.skincolor
									spark.colorized = true
								else
									spark.scale = $ * 3/4
									if mo.ringslinger.powers[RSPOWER_PIERCE]
										spark.color = SKINCOLOR_RED
										spark.colorized = true
									end
								end
							end
							if (i - 2) % 10 == 0
								ring(rail.x,rail.y,rail.z,rail.scale/2,rail.angle)
							end
						end
						
						local prevx = rail.x
						local prevy = rail.y
						local prevz = rail.z
						
						if rail.momx or rail.momy
							P_XYMovement(rail)
							if not rail.valid
								break
							end
						end
						if rail.momz
							P_ZMovement(rail)
							if not rail.valid
								break
							end
						end
						
						if (not rail.valid) or (xx == rail.x and y == rail.y and z == rail.z)
							break
						end
					end
					if rail and rail.valid
						ring(rail.x,rail.y,rail.z,rail.scale,rail.angle)
						S_StartSound(rail, sfx_gofra2)
						P_KillMobj(rail)
					end
				end
				
				return true
			end
		})
		
		RingSlinger.AddWeapon({
			name = "FastAutomatic",
			viewsprite = "RNGAD0",
			hudsprite = "BATOIND",
			mt = MT_RSPICO_THROWNAUTOMATICFAST,
			sound = sfx_rs_aut,
			scale = FRACUNIT * 10/6,
			viewoffset = 0*FRACUNIT,
			auto = true,
			delay = 5,
			cost = 2,
			shake = 1
		})
		
		--Define RS NEO stuff here.
		RingSlinger.Skins["bouncesonic"] = {
			ammo = 45,--Maximum ammo.
			weapons = {RSWPN_BOUNCE, RSWPN_SEEKER}--Main, offhand
		}
		RingSlinger.Skins["metsonsonic"] = {
			ammo = 40,--Maximum ammo.
			weapons = {RSWPN_SCATTER, RSWPN_AUTOMATIC}--Main, offhand
		}
		RingSlinger.Skins["vvvsonic"] = {
			ammo = 30,--Maximum ammo.
			weapons = {RSWPN_SPLASH, RSWPN_ACCEL}--Main, offhand
		}
		RingSlinger.Skins["lilsonic"] = {
			ammo = 45,--Maximum ammo.
			weapons = {RSWPN_BOUNCE, RSWPN_SEEKER}--Main, offhand
		}
		RingSlinger.Skins["tailssonic"] = {
			ammo = 45,--Maximum ammo.
			weapons = {RSWPN_SEEKER, RSWPN_INFINITY}--Main, offhand
		}
		RingSlinger.Skins["bombsonic"] = {
			ammo = 45,--Maximum ammo.
			weapons = {RSWPN_MOLOTOV, RSWPN_BURST}--Main, offhand
		}
		RingSlinger.Skins["picoronic"] = {
			ammo = 40,--Maximum ammo.
			weapons = {RSWPN_AUTOMATIC, RSWPN_FLAME}--Main, offhand
		}
		RingSlinger.Skins["platformersonic"] = {
			ammo = 30,--Maximum ammo.
			weapons = {RSWPN_GRENADE, RSWPN_BOUNCE}--Main, offhand
		}
		RingSlinger.Skins["standingsonic"] = {
			ammo = 35,--Maximum ammo.
			weapons = {RSWPN_SPLASH, RSWPN_STONE}--Main, offhand
		}
		RingSlinger.Skins["copysonic"] = {
			ammo = 45, --Maximum ammo.
			weapons = {RSWPN_SCATTER, RSWPN_AUTOMATIC}--Main, offhand
		}
		RingSlinger.Skins["knuxsonic"] = {
			ammo = 50, --Maximum ammo.
			weapons = {RSWPN_STONE, RSWPN_NORMALFAST}--Main, offhand
		}
		RingSlinger.Skins["picoslammyt"] = {
			ammo = 40, --Maximum ammo.
			weapons = {RSWPN_RAIL, RSWPN_FLASH}--Main, offhand
		}
		RingSlinger.Skins["picodssonic"] = {
			ammo = 40, --Maximum ammo.
			weapons = {RSWPN_PICOGIGA, RSWPN_SPLASH}--Main, offhand
		}
		RingSlinger.Skins["goofysonic"] = {
			ammo = 50, --Maximum ammo.
			weapons = {RSWPN_GOOFYEXPLOSION, RSWPN_GOOFYRAIL}--Main, offhand
		}
		RingSlinger.Skins["picoyonic"] = {
			ammo = 55, --Maximum ammo.
			weapons = {RSWPN_FASTAUTOMATIC, RSWPN_SEEKER}--Main, offhand
		}
		RingSlinger.Skins["picojohnic"] = {
			ammo = 40, --Maximum ammo.
			weapons = {RSWPN_AUTOEXPLOSION, RSWPN_PICOGIGA}--Main, offhand
		}
		
		print("RS Neo Support for PicoSonics has been loaded!")
		for player in players.iterate do
			S_StartSound(player.realmo, sfx_utsave, true)
		end
	end
end)
