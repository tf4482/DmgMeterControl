# DmgMeterControl

Two hotkeys for Blizzard's built-in damage meter: one shows or hides all damage meter
windows, the other resets all damage meters.

## Features

- **Show or hide** - one key switches all damage meter windows on or off, through
  Blizzard's own "Enable Damage Meter" option, so the state survives `/reload`.
- **Reset** - one key clears all damage meter sessions.
- **Key bindings** - both keys are set in Options > Keybindings > DmgMeterControl or on
  the settings page.
- **Remembered** - settings are saved per account, or per character with one checkbox;
  default is off.
- **Settings page** - all options in the game menu under Options > AddOns, also opened
  from the addon compartment menu.
- **Chat commands** - every action can also be run by slash command.

## Screenshots

![Key bindings in Options > Keybindings](docs/keybindings.png)

## Install

1. Download `DmgMeterControl-vX.Y.Z.zip` from the
   [releases](https://github.com/tf4482/DmgMeterControl/releases) (or CurseForge, Wago).
2. Unzip it into `World of Warcraft/_forever_/Interface/AddOns/`.
3. Restart the game or type `/reload`.

## Usage

```text
/dmc                  show the current state
/dmc toggle           show or hide all damage meters
/dmc reset            reset all damage meters
/dmc character on     use settings for this character only
/dmc character off    use the account settings again
/dmc debug on         show what the addon does, until /reload
/dmc config           open the settings page
/dmc help             list all commands
```

`/dmgmetercontrol` works as a long alias of `/dmc`.

## Examples

- Before a boss pull: press the reset key so the meter shows only that fight.
- Clean screen while questing: press the toggle key to hide all meters, press it again
  to bring them back.
- In a macro: `/dmc reset` clears the meters together with other pull commands.
- Meter still invisible after toggling on: its Edit Mode visibility (for example "In
  combat") decides when it appears; `/dmc` shows a hint then.

## Develop

Check the code with [Luacheck](https://github.com/lunarmodules/luacheck) before each commit
(CI runs it on every push):

```text
luacheck .
```

Deploy locally: run `deploy.bat`; it builds `release/DmgMeterControl-vX.Y.Z.zip` from `VERSION`.

Release: set `VERSION` to `X.Y.Z`, then push an annotated tag `vX.Y.Z`; GitHub Actions
packages the addon with the BigWigs packager and publishes it.

## License

All rights reserved, see [LICENSE](LICENSE).
