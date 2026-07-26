--!strict

-- map just copies rojo's `.project.json`
export type Env = "any" | "client" | "server"
export type PropertyDescriptor = {
    [string]: any,
}
export type InstanceDescriptor = {
    ["$className"] : string,
    ["$properties"] : {
        [string] : any | {
            [string]: any,
        },
    }?,
    
    -- makwira extenstions
    ["$entry"]: boolean?,
    --["$postinstall"]: boolean?,

    -- mean instances
    [string]: InstanceDescriptor,
}
export type Index = {
    name : string,
    tree : InstanceDescriptor,
    emitLegacyScripts : boolean,

    -- this flag confirms that this project is makwira package
    ["$makwira"]: true,

    -- makwira extenstions
    ["$dependencies"]: { string }?,
    ["$env"]: Env,
    ["$version"]: string,
}

return nil