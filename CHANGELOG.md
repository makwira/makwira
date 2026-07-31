## Changelog

### [Unreleased]
#### v0.1.0-dev.3
- Changed:
    - `Install` -> `Add`, `Uninstall` -> `Remove`.
- Added:
    - lock file (like `wally.toml`).
#### v0.1.0-dev.2
- Replaced:
    - `init.luau` with `$entry` field.
    - `makwira.project` with `makwira.project.json` for all packages (including local).
    - Naming `tree` element with `init`.
- Added:
    - **Required** `makwira.versions.json` file.
    - ~~Postinstall (`$postinstall` field)~~
    - Tagging support for `Tags` properties.
    - `ColorSequence` and `NumberSequence` types with Rojo-implemention-style.
    - `Pointer` custom type ([for new roblox update](https://devforum.roblox.com/t/studio-beta-reference-instances-directly-with-attributes/4753441)).
- Changed:
    - `Face` -> `Faces` (mistake).
    - Package entity and proxy ModuleScript parenting. Now they will be parented after tree building.
#### v0.1.0-dev.1
- I don't know