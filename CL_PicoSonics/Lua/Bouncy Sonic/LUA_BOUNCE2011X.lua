local function BounceEXECheck(mo, exe)
	if (mo and mo.valid and mo.player and mo.player.valid) // player
	and (exe and exe.valid and exe.type == MT_SONICEXE) // exe
		/*
		if (mo.momz < 0) then
			if (mo.z + mo.momz > exe.z + exe.height) then
				return false;
			end
		elseif (mo.z > exe.z + exe.height) then
			return false;
		end

		if (mo.momz > 0) then
			if (mo.z + mo.height + mo.momz < exe.z) then
				return false;
			end
		elseif (mo.z + mo.height < exe.z) then
			return false;
		end
		*/
		
		if mo.z + mo.height < exe.z or exe.z + exe.height < mo.z then return end
		
		local player = mo.player
		
		CONS_Printf(player, "YOU'RE HERE!")
		
		if EXE_CanStunX(mo)
		or player.bouncygroundpounding
		or player.lilsuperjumping
			if player.bouncygroundpounding
			or player.lilsuperjumping
				EXE_DoPain(exe,mo,true)
				if player.lilsuperjumping
					player.lilsjumpfalling = true
					player.lilsuperjumping = 0
					player.lilsuperjumpspeed = 32
					player.lilspring_twirl = false
				end
			else
				EXE_DoPain(exe,mo)
			end
		end
	end
end)

local function BounceEXEMoveCheck(exe, mo)
	BounceEXECheck(mo, exe)
end

addHook("MobjMoveCollide", BounceEXECheck, MT_PLAYER)
addHook("MobjCollide", BounceEXECheck, MT_PLAYER)