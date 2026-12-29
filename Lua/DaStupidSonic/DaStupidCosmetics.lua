local PS = PicoSonics
local DSS = PS.DaStupidInfo

freeslot("MT_DSSHAT", "S_DSSHAT", "SPR_DASMARTGLASS", "SPR_DASMARTBOW")
mobjinfo[MT_DSSHAT] = {
	dispoffset = 1,
	flags = MF_NOGRAVITY|MF_NOCLIP|MF_NOBLOCKMAP|MF_NOCLIPHEIGHT,
	spawnstate = S_DSSHAT
}

states[S_DSSHAT].sprite = SPR_DASMARTGLASS
states[S_DSSHAT].nextstate = S_DSSHAT
states[S_DSSHAT].tics = -1

local function DoSkinColorCheck(player)
	if not (player and player.valid) return end
	if not (player.mo and player.mo.valid) return end

	if player.skincolor == SKINCOLOR_PICODASMARTCOLOR
		return true
	end
	if player.skincolor == SKINCOLOR_PICOCAPECODED
		return true
	end
	return false
end

addHook("MobjDeath", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.target and mo.target.valid and mo.target.player) return end
	
	mo.target.dsshatmobj = nil
end, MT_DSSHAT)


addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.target and mo.target.valid and mo.target.player) return end
	local player = mo.target.player
	
	if not DoSkinColorCheck(player) // if we're not using the color...
	or not player.dsscosmetics
		P_KillMobj(mo) // kill the hat
	end
end, MT_DSSHAT)

--Workaround to get the consoleplayer's camera mobj... ugh
local consoleplayer_camera = nil
local function getcam(v, player, camera)
    consoleplayer_camera = camera
end
hud.add(getcam, "game")

--Spawn the hat and attach it to a player mobj
addHook("PlayerThink", function(player)
	if not (player.mo and player.mo.valid)
		return
	end
	
	if player.mo.skin ~= DSS.skinofchoice
	and player.mo.skin ~= "copysonic"
		return
	end
	
	if player.cos_hat == nil
		player.cos_hat = 0
	end
	
	if not DoSkinColorCheck(player)
		return
	end
	
	/*
	if player.cos_hat > 0
		return
	end
	
	if (player.cos_hat > 0 and player.mo.valid and player.mo.dsshatmobj and player.mo.dsshatmobj.valid)
		P_KillMobj(player.mo.dsshatmobj)
		player.mo.dsshatmobj = nil
		return
	end
	*/
	local hm = player.mo.dsshatmobj
	if (hm and hm.valid)
		return
	end
	
	local mo = player.mo
	
	local hm = P_SpawnMobj(mo.x,mo.y,mo.z,MT_DSSHAT)
	mo.dsshatmobj = hm
	hm.target = mo
	hm.state = S_DSSHAT
	hm.tics = -1
	hm.color = SKINCOLOR_GREEN
	return hm
end, MT_PLAYER)

--Hat thinker, follow the player and set color / angle / flip
addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	local target = mo.target
	if not (target and target.valid and target.player and target.dsshatmobj == mo)
		P_KillMobj(mo)
		return
	end
	
	local player = target.player
	local height = target.height
	
	--Decide to draw the hat or not
	if (target.flags2 & MF2_DONTDRAW)
	or (target.espio_battleopacity != nil)--shit
	or (target.flags & MF_NOCLIPTHING)
	or (consoleplayer_camera == nil)
	or (consoleplayer_camera.chase == false)
		mo.flags2 = $ | MF2_DONTDRAW
	else
		mo.flags2 = $ & ~MF2_DONTDRAW
	end
	
	--Gravity flip stuff
	if target.eflags & MFE_VERTICALFLIP
		height = 0
		mo.eflags = $|MFE_VERTICALFLIP
		mo.flags2 = $|MF2_OBJECTFLIP
	else
		mo.eflags = $ & ~MFE_VERTICALFLIP
		mo.flags2 = $ & ~MF2_OBJECTFLIP
	end
	
	--Track the player
	mo.scale = target.scale
	mo.destscale = target.destscale
	mo.angle = player.drawangle
	mo.state = S_DSSHAT
	if player.skincolor == SKINCOLOR_PICOCAPECODED
		mo.sprite = SPR_DASMARTBOW
	else
		mo.sprite = SPR_DASMARTGLASS
	end
	if player.skincolor == SKINCOLOR_PICOCAPECODED
		if player.mo.skin == "copysonic"
			mo.color = player.mo.color
		else
			mo.color = SKINCOLOR_CHARTREUSE
		end
	else
		mo.color = SKINCOLOR_GREEN
	end
	local skinoffset = 0
	if player.mo.skin == DSS.skinofchoice
		skinoffset = -3
	end
	--Standard hat
	if player.skincolor == SKINCOLOR_PICOCAPECODED
		local _x = cos(mo.angle) * 4
		local _y = sin(mo.angle) * 4
		P_MoveOrigin(mo,target.x + _x,target.y + _y,target.z + height + skinoffset*FRACUNIT)
	else
		P_MoveOrigin(mo,target.x,target.y,target.z + height + skinoffset*FRACUNIT)
	end
end, MT_DSSHAT)

