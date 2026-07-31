--!strict

-- makwira

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira
local Utils = MakwiraFolder.Utils
local Converter = require(Utils.Converter)
local Storage = require(Utils.Storage)

-- types
local TypesFolder = MakwiraFolder.Types
local LockTypes = require(TypesFolder.Lock)

-- packages setup
local PackagesLock = Storage.Lock
assert(PackagesLock ~= nil, `No packages lock.`)

local Lockr = {}

function Lockr.ReadLock(): LockTypes.Lock
    local Loader = loadstring(PackagesLock.Source :: string) :: () -> LockTypes.Lock
    assert(Loader, "Failed to parse Lock file source.")
    return (Loader() or {}) :: LockTypes.Lock
end
function Lockr.AddToLock(Alias: string, Target: string | Instance)
    local CurrentLock = Lockr.ReadLock()
    CurrentLock[Alias] = Target

    local Entries = {}
    for A: string, T in CurrentLock do
        local Value = if typeof(T) == "Instance" then Converter.GetSafePath(T) else `"{T}"`
        table.insert(Entries, `    ["{A}"] = {Value}`)
    end

    PackagesLock.Source = "return {" .. `\r\n{table.concat(Entries, ",\r\n")}\r\n` .. "}"
end
function Lockr.RemoveFromLock(Alias: string)
    local CurrentLock = Lockr.ReadLock()
    CurrentLock[Alias] = nil

    local Entries = {}
    for A, T in CurrentLock do
        local Value = if typeof(T) == "Instance" then Converter.GetSafePath(T) else `"{T}"`
        table.insert(Entries, `    ["{A}"] = {Value}`)
    end

    PackagesLock.Source = if next(Entries) ~= nil
        then "return {\r\n" .. table.concat(Entries, ",\r\n") .. ",\r\n}"
        else "return {}"
end

return Lockr