local function fangheistload()
	if not FangsHeist then return end
	if not FangsHeist.makeCharacter return end
	if loadedmod then return end
	
	FangsHeist.makeCharacter("bouncesonic", {pregameBackground = "FH_PREGAME_BSONIC"})
	FangsHeist.makeCharacter("lilsonic", {pregameBackground = "FH_PREGAME_LSONIC"})
	FangsHeist.makeCharacter("bombsonic", {pregameBackground = "FH_PREGAME_ESONIC"})
	FangsHeist.makeCharacter("vvvsonic", {pregameBackground = "FH_PREGAME_SONIC"})
	FangsHeist.makeCharacter("tailssonic", {pregameBackground = "FH_PREGAME_TSONIC"})
	FangsHeist.makeCharacter("metsonsonic", {pregameBackground = "FH_PREGAME_UMSONIC"})
	FangsHeist.makeCharacter("picoronic", {pregameBackground = "FH_PREGAME_RONIC"})
	FangsHeist.makeCharacter("standingsonic", {pregameBackground = "FH_PREGAME_SONIC"})
	FangsHeist.makeCharacter("platformersonic", {pregameBackground = "FH_PREGAME_PLSONIC"})
	FangsHeist.makeCharacter("copysonic", {pregameBackground = "FH_PREGAME_COPSONIC"})
	FangsHeist.makeCharacter("knuxsonic", {pregameBackground = "FH_PREGAME_RONIC"})
	FangsHeist.makeCharacter("picoslammyt", {pregameBackground = "FH_PREGAME_SLAMMYT"})
	FangsHeist.makeCharacter("picodssonic", {pregameBackground = "FH_PREGAME_PDSS"})
	FangsHeist.makeCharacter("goofysonic", {pregameBackground = "FH_PREGAME_SONIC"})
	FangsHeist.makeCharacter("picoyonic", {pregameBackground = "FH_PREGAME_BSONIC"})
	FangsHeist.makeCharacter("picojohnic", {pregameBackground = "FH_PREGAME_JOHNIC"})
	
	FangsHeist.addHook("PlayerHit", function(attack, victim)
		if attack.mo.skin == "platformersonic"
		and attack.platformerspinning
		S_StopSoundByID(attack.mo, sfx_dmga1)
		S_StopSoundByID(attack.mo, sfx_dmga2)
		S_StopSoundByID(attack.mo, sfx_dmga3)
		S_StopSoundByID(attack.mo, sfx_dmga4)
		S_StopSoundByID(attack.mo, sfx_dmgb1)
		S_StopSoundByID(attack.mo, sfx_dmgb2)
		S_StopSoundByID(attack.mo, sfx_dmgb3)
		S_StopSoundByID(attack.mo, sfx_dmgb4)
		S_StopSoundByID(victim.mo, sfx_dmga1)
		S_StopSoundByID(victim.mo, sfx_dmga2)
		S_StopSoundByID(victim.mo, sfx_dmga3)
		S_StopSoundByID(victim.mo, sfx_dmga4)
		S_StopSoundByID(victim.mo, sfx_dmgb1)
		S_StopSoundByID(victim.mo, sfx_dmgb2)
		S_StopSoundByID(victim.mo, sfx_dmgb3)
		S_StopSoundByID(victim.mo, sfx_dmgb4)
			// completely remove all dmg noises...
			S_StartSound(attack.mo, sfx_ptpunc)
		end
	end)
	
	loadedmod = true
end

fangheistload()

if not loadedmod then
	addHook("AddonLoaded", fangheistload)
end