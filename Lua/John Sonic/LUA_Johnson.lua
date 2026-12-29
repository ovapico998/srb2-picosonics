print("johnson run")

local function JohnsonSpawn(mo, infl, source, dmgt)
	if not (mo and mo.valid) return end
	if not (source and source.valid) return end
	
	if source.skin ~= "picojohnic" return end
	
	if mo.didjohnsonmessage == nil
		mo.didjohnsonmessage = 0
	end
	
	local johnson = P_SpawnMobjFromMobj(mo, 0, 0, 0, MT_JOHNICJOHNSON)
	if johnson and johnson.valid
		johnson.target = mo.target
		johnson.scale = source.scale
		A_FaceTarget(johnson)
		P_SetObjectMomZ(johnson, 15*FRACUNIT)
		if mo.didjohnsonmessage == 0
			local message = "<\x83Johnson\x80> Hey, you saved me! Thanks!"
			if multiplayer
				chatprint(message)
			else
				print(message)
			end
		end
		mo.didjohnsonmessage = 1
		if source and source.valid
			S_StartSound(source, sfx_jnstar)
		end
	end
end

addHook("MobjDeath", JohnsonSpawn, MT_CYBRAKDEMON)
addHook("MobjDeath", JohnsonSpawn, MT_BIGSONIC)

addHook("MobjThinker", function(mo)
	if not (mo and mo.valid) return end
	if not (mo.target and mo.target.valid) return end
	
	local floorsector = (mo.target.floorrover and mo.target.floorrover.sector) or mo.target.subsector.sector
	local special = GetSecSpecial(floorsector.special, 1)
	local overpit = (special == 6 or special == 7)
	
	A_FaceTarget(mo)
	
	if abs(P_AproxDistance(mo.x-mo.target.x, mo.y-mo.target.y)) > 4096*FRACUNIT
	and not overpit
		P_SetOrigin(mo, mo.target.x, mo.target.y, mo.target.z)
		S_StartSound(mo, sfx_jnpop)
	end
end, MT_JOHNICJOHNSON)