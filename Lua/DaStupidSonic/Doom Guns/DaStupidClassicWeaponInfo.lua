local PS = PicoSonics
local DSS = PS.DaStupidInfo

// hi dataminer
// i tried doing things
// they did not really work out
// i'll figure it out later bro

local function DSSFormWeapon(struct, sprite, frame, tics, action, var1, var2, nextstate, flashsprite)
	struct.sprite = sprite or SPR_NULL
	struct.frame = frame or A
	struct.tics = tics or -1
	struct.action = action or nil
	struct.var1 = var1 or nil
	struct.var2 = var2 or nil
	struct.nextstate = nextstate or S_NULL
	struct.flashsprite = flashsprite or SPR_NULL
end

addHook("PlayerSpawn", function(player)
	if not (player and player.valid) return end
	
	if not player.dssweaponinfo
		player.dssweaponinfo = {
			["shotgun"] = {
				spawnstate = DSSFormWeapon(spawnstate, SPR_DASTUPIDSHOTGUNBASE, 
			}
		}
	end
end)


