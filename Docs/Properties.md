## Supported properties types

> **WARNING!!** Makwira doesn't support implicit non-native types.

Makwira supports same types as [Rojo implements](https://rojo.space/docs/v7/properties/), but behaivor of some types is changed in Makwira.

### `Enum`
> Have custom behaivor

It is integer corresponding to the Enum item value [(this example is taken from Rojo Enum documentation)](https://rojo.space/docs/v7/properties/#enum)
```json
"Face": {
    "Enum": 5
}
```

or string corresponding to the Enum item
```json
"Capabilities": {
    "Enum": "SecurityCapability.LoadUnownedAsset"
}
```

### `Pointer`
> Custom type

It is object corresponding to target Instance from tree. Starts from `tree` content.
```json
"PrimaryPart": {
    "Pointer": {"path":{"to":"part"}}
}