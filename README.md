# makwira

[![latest version](https://img.shields.io/badge/latest%20version-v0.1.0--dev.1-green)](/CHANGELOG.md#v010-dev1)

[![install](https://img.shields.io/badge/install-red?logo=roblox)](#how-to-install)

> [TODOs](/TODO.md)

Makwira - pluginless package manager for Roblox, which works in Roblox Studio.

## Why makwira?
- Native: makwira is a Roblox-Studio-native tool, which uses native `require` for import.
- Rojo-compatible: Do you use Rojo? makwira works perfectly with Rojo!

## How to install?

### Install `.rbxm`
> Only for Roblox Studio
1. Download [latest `.rbxm` from Releases](https://github.com/makwira/makwira/releases).
2. Insert `.rbxm` into ReplicatedStorage (`Insert` -> `Insert Roblox Model`).

### Clone makwira to your project
> Only for Rojo
1. Clone makwira repository to your project
```bash
cd <your project>/makwira
git clone https://github.com/makwira/makwira.git
```
2. Map makwira to `ReplicatedStorage` in `default.project.json` (or your `project.json`)
```json
{
    <...>
    "tree": {
        "$className": "DataModel",
        "ReplicatedStorage": {
            "makwira": {
                "$path": "<your project>/makwira/makwira"
            }
        }
    }
}
```

## Usage
> **WARNING! Before using online packages you MUST enable HTTP requests! If your game isn't published, then just run `game.HttpService.HttpEnabled = true` in commandbar, if published, then `<...>`.**

You need to `require` makwira to interact with it.
```lua
local makwira = require(game.ReplicatedStorage.makwira)
```

To install package use `makwira.Install`:
```lua
makwira.Install("github@my/pkg", "^2.4.2") -- install from github
makwira.Install(script.MyPkg) -- install local package
makwira.Install("roblox@123456789") -- install from roblox
```

## Project structure
See [there](/Docs/Project.md).