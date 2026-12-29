rawset(_G, "PicoSonics", {
fanggamemode = nil,
legacysupport = 0
})

if FangsHeist
and PicoSonics.fanggamemode == nil
	PicoSonics.fanggamemode = FangsHeist.getGamemode()
end

-- Dofolder script created by MIDIMan

// sol form
if not solchars
    rawset(_G, "solchars", {})
end

rawset(_G,'L_DoBrakes', function(mo,factor)
	mo.momx = FixedMul($,factor)
	mo.momy = FixedMul($,factor)
	mo.momz = FixedMul($,factor)
end)

rawset(_G,'L_DoBrakesZ', function(mo,factor)
	mo.momz = FixedMul($,factor)
end)
// L_DoBrakes & L_DoBrakesZ
// Akin to L_Choose, both also made by Clairebun.
// Useful for Slammy T. & John Sonic

rawset(_G, "PS_CheckFreeslot", function(item)
    local function CheckItem(item)
        return _G[item]
    end
    return pcall(CheckItem, item)
end)
// Freeslot check
// For 2011X support

// all the freeslots in the entire mod
dofile("Freeslots")

// init file for character lua
dofile("Character Init")

// all the commands in the entire mod
dofile("Commands")

// mostly big sonic related functions
dofile("New Functions.lua")

// check walls before we do anything else i guess? idk
dofile("WallCheck")

// other stuff
dofile("GLOBAL")
dofile("Sol")
dofile("Misc Colors")
dofile("CommandDefaults")
dofile("Ringslinger NEO")
dofile("Fang's Heist")