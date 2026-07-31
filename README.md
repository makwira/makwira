# makwira

[![latest version](https://img.shields.io/badge/latest%20version-v0.1.0--dev.3-green)](/CHANGELOG.md#v010-dev3)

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

1. Add makwira repository to your project as submodule

```bash
cd <your project>
git submodule add https://github.com/makwira/makwira.git
```

2. Map makwira to `ReplicatedStorage`.
   - To sync makwira packages to your Rojo package:
     1. Enable syncback in Rojo plugin (disconnect before enabling): `Settings` -> `UNSTABLE` `Two-Way Sync`.
     2. Map packages index store `Index` to `ReplicatedStorage`, map server packages store `Packages` to `ServerScriptService` and client-or-any packages store `Packages` to `ReplicatedStorage` in `default.project.json` (or your `project.json`).
     3. After packages sync you can disable syncback (see first step), but you need to enable syncback every time when you want to sync packages.

```json
{
    <...>
    "tree": {
        "$className": "DataModel",
        "ReplicatedStorage": {
            "Makwira": {
                "$path": "<your project>/makwira/makwira"
            },
            "Packages": {
                "$path": "<your project>/Packages/ClientOrAny"
            },
            "Index": {
                "$className": "Folder",
                "$path": "<your project>/Packages/Index"
            }
        },
        "ServerScriptService": {
            "Packages": {
                "$path": "<your project>/Packages/Server"
            }
        }
    }
}
```

## Usage

> **WARNING! Before using online packages you MUST enable HTTP requests! If your game isn't published, then just run `game.HttpService.HttpEnabled = true` in commandbar, if published, then `Allow HTTP Requests` in `Home` -> `Game Settings` -> `Security`.**

You need to `require` makwira to interact with it.

```lua
local makwira = require(game.ReplicatedStorage.Makwira)
```

To install package use `makwira.Add`:

```lua
makwira.Add("github@my/pkg", "^2.4.2") -- install from github
makwira.Add(game.path.to.MyPkg) -- install local package
makwira.Add("roblox@123456789") -- install from roblox
```

or manually add your package to `game.ReplicatedStorage.Lock` `ModuleScript`:

```lua
return {
    <...>,
    ["githubpackage"] = "github@my/pkg@^2.4.2", -- install from github
    ["localpackage"] = game.path.to.MyPkg, -- install local package
    ["packagefromroblox"] = "roblox@123456789", -- install from roblox
    <...>
}
```

and sync changes:

```lua
makwira.Sync()
```

To use package just `require` your module from `game.ReplicatedStorage.Index`:

```lua
local mypkg = require(game.ReplicatedStorage.Index.MyPkg)
```

## Project structure

See [there](/Docs/Project.md).
