-- DmgMeterControl: hotkeys to show or hide and to reset Blizzard's built-in damage meters

local _, ns = ...

-- CVar behind Blizzard's "Enable Damage Meter" option; it shows or hides all meter windows
local CVAR = "damageMeterEnabled"

-- key binding labels in Options > Keybindings
BINDING_NAME_DMGMETERCONTROL_TOGGLE = "Show or hide damage meters"
BINDING_NAME_DMGMETERCONTROL_RESET = "Reset damage meters"

-- whether this client has Blizzard's damage meter
local function Available()
  return C_DamageMeter ~= nil and C_CVar.GetCVar(CVAR) ~= nil
end

-- whether Blizzard's damage meter is switched on
local function Enabled()
  return C_CVar.GetCVar(CVAR) == "1"
end

-- one warning line when the client lacks the damage meter
local function Unavailable()
  ns.Warn("Blizzard damage meter unavailable on this client")
end

-- current state, with a hint when Blizzard's own visibility keeps the meter hidden
local function Status()
  if not Available() then
    return Unavailable()
  end
  local hint = ""
  if Enabled() and DamageMeter and not DamageMeter:IsShown() then
    hint = ns.Color("warning", " (hidden by its Edit Mode visibility setting right now)")
  end
  ns.Status("damage meters", (Enabled() and ns.Color("success", "shown") or ns.Color("muted", "hidden")) .. hint)
  ns.Status("per character", ns.OnOff(ns.char.perCharacter))
end

-- show or hide all damage meter windows through Blizzard's own option
local function Toggle()
  if not Available() then
    return Unavailable()
  end
  local value = Enabled() and "0" or "1"
  ns.Debug("set " .. CVAR .. " to " .. value)
  if not C_CVar.SetCVar(CVAR, value) then
    return ns.Error("damage meters could not be switched")
  end
  Status()
end

-- clear all damage meter sessions
local function Reset()
  if not Available() then
    return Unavailable()
  end
  ns.Debug("C_DamageMeter.ResetAllCombatSessions")
  C_DamageMeter.ResetAllCombatSessions()
  ns.Success("damage meters reset")
end

-- switch per-character settings and report the new state
local function PerCharacter(enabled)
  ns.Set("perCharacter", enabled)
  Status()
end

-- saved state; settings page with both key bindings once loaded
ns.Store("DmgMeterControlDB", {}, function()
  ns.Settings()
  ns.Keybinding("DMGMETERCONTROL_TOGGLE", BINDING_NAME_DMGMETERCONTROL_TOGGLE)
  ns.Keybinding("DMGMETERCONTROL_RESET", BINDING_NAME_DMGMETERCONTROL_RESET)
end)

-- chat commands; the key bindings call toggle and reset
ns.Command({ name = "toggle", help = "show or hide all damage meters", run = Toggle })
ns.Command({ name = "reset", help = "reset all damage meters", run = Reset })
ns.Command({
  name = "character",
  help = "use settings for this character only, or the account's",
  args = { { name = "state", choices = { "on", "off" } } },
  run = function(args) PerCharacter(args.state == "on") end,
})
ns.Command({
  name = "debug",
  help = "show what the addon does in chat, until /reload",
  args = { { name = "state", choices = { "on", "off" } } },
  run = function(args)
    ns.debug = args.state == "on"
    ns.Status("debug", ns.OnOff(ns.debug))
  end,
})
ns.Command({ name = "config", help = "open the settings page", run = ns.OpenSettings })
ns.Slash({ "/dmc", "/dmgmetercontrol" }, Status)
