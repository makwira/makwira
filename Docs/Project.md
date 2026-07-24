## Project structure
Every package ~~(except local packages)~~ must have `makwira.project.json`.

Makwira project structure copies [Rojo project structure](https://rojo.space/docs/v7/project-format/), but with custom extensions.

```json
{
    "name": <name of project (package)>,
    "tree": <tree of instances>,
    "emitLegacyScripts"?: <don't convert LocalScript and Script to Script with RunContext?>,
    "$makwira": true,
    "$env": <package env, "any" | "client" | "server">,
    "$version": <semver version>
}
```

| Field | Required? | Description | Type |
|--|--|--|--|
|`$makwira`|**Yes**|Means this project is makwira project|`true`|
|`name`|**Yes**|Project name|string|
|`$env`|**Yes**|Project environment|`any` \| `client` \| `server`|
|`$version`|**Yes**|Project SemVer version|string|
|`tree`|**Yes**|[Description](#instances-tree)|table|
|`emitLegacyScripts`|No|Don't convert LocalScript and Script to Script with RunContext?|boolean. Default value: `false`|

#### [Compatible with Rojo](/Docs/Rojo.md#project-structure)

### Instances tree
Instances tree contains project instances. Tree based on [instances descriptors](#instances-descriptors).

### Instances descriptors

Makwira instances descriptors structure copies [Rojo instance description structure](https://rojo.space/docs/v7/project-format/#instance-description), but with custom extensions.

```json
{
    "$className": <class name>,
    "$properties": <properties. pairs of `key: value`, where value can be native (primitive) or explicit (makwira doesn't support implicit)>,
    <instance name>: <instance descriptor>,
    <...>
}
```

| Field | Required? | Description | Type |
|--|--|--|--|
|`$className`|**Yes**|Instance class name. Required for all instances, including services (now)|string|
|`$properties`|No|Instance properties. Contains `key: value` pairs, where `value` can be native (primitive) or explicit (property descriptor). [Property descriptor description](#properties-descriptors)|table|
|others|No|Mean instances.|[Instances descriptors](#instances-descriptors)|

#### [Compatible with Rojo](/Docs/Rojo.md#instances-descriptor)

### Properties descriptors
> Makwira doesn't support implicit value for non-native values.

Properties descriptors contain non-native values.

Follows [Rojo properties](https://rojo.space/docs/v7/properties/#property-type-support).

Supported values types:
- Implemented
    - `BrickColor`, `Color3`, `Color3uint8`, `Axes`,
    `BinaryString`, `Face`, `Font`, `NumberRange`,
    `PhysicalProperties`, `Ray`, `Rect`, `UDim`,
    `UDim2`, `Vector2`, `Vector3`, `Vector3int16`,
    `Enum`, `CFrame`.
- Native or native-like
    - `Attributes`, `Bool`, `Content`, `Float32`,
    `Float64`, `Int32`, `Int64`, `Tags`,
    `String`, `ProtectedString`.

### Scripts source find
Makwira fetches scripts source in Github repo (if package source is `Github`) or locally (if package source is `Local` or `Roblox`).

Makwira uses `.server` suffix for find `Script`s (or `Script`s with `Server` `RunContext`) and  `.client` suffix for find `LocalScript`s (or `Script`s with `Client` `RunContext`).