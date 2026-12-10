-- DmgMeterControl: hotkeys to show or hide and to reset Blizzard's built-in damage meters

local ADDON, ns = ...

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

-- settings page category, set once the addon is loaded
local category

-- open the settings page
local function OpenSettings()
  Settings.OpenToCategory(category:GetID())
end

-- key binding row on the settings page; skipped when the binding is unknown
local function Keybinding(layout, bindingName, label)
  local index = C_KeyBindings.GetBindingIndex(bindingName)
  if index then
    local initializer = CreateKeybindingEntryInitializer(index, true)
    initializer:AddSearchTags(label)
    layout:AddInitializer(initializer)
  end
end

-- settings page with both key bindings and the addon compartment entry; no saved
-- settings, the game's key binding options decide account or character
local function SetupSettings()
  local title = C_AddOns.GetAddOnMetadata(ADDON, "Title") or ADDON
  local layout
  category, layout = Settings.RegisterVerticalLayoutCategory(title)
  Settings.RegisterAddOnCategory(category)
  Keybinding(layout, "DMGMETERCONTROL_TOGGLE", BINDING_NAME_DMGMETERCONTROL_TOGGLE)
  Keybinding(layout, "DMGMETERCONTROL_RESET", BINDING_NAME_DMGMETERCONTROL_RESET)
  if AddonCompartmentFrame then
    AddonCompartmentFrame:RegisterAddon({
      text = title,
      icon = C_AddOns.GetAddOnMetadata(ADDON, "IconTexture"),
      notCheckable = true,
      func = OpenSettings,
    })
  end
end

-- event handlers by event name
local events = {}

-- own addon loaded: build the settings page
function events.ADDON_LOADED(name)
  if name == ADDON then
    SetupSettings()
  end
end

-- one frame dispatching all events above
local frame = CreateFrame("Frame")
for event in pairs(events) do
  -- skip events this client does not know
  if C_EventUtils.IsEventValid(event) then frame:RegisterEvent(event) end
end
frame:SetScript("OnEvent", function(_, event, ...)
  events[event](...)
end)

-- chat commands; the key bindings call toggle and reset
ns.Command({ name = "toggle", help = "show or hide all damage meters", run = Toggle })
ns.Command({ name = "reset", help = "reset all damage meters", run = Reset })
ns.Command({
  name = "debug",
  help = "show what the addon does in chat, until /reload",
  args = { { name = "state", choices = { "on", "off" } } },
  run = function(args)
    ns.debug = args.state == "on"
    ns.Status("debug", ns.OnOff(ns.debug))
  end,
})
ns.Command({ name = "config", help = "open the settings page", run = function() OpenSettings() end })
ns.Slash({ "/dmc", "/dmgmetercontrol" }, Status)
