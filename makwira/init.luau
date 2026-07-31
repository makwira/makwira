--!strict

-- makwira

-- services
local HTTPService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira
local Utils = MakwiraFolder.Utils
local Constants = require(Utils.Constants)
local Fetch = require(Utils.Fetch)
local Converter = require(Utils.Converter)
local Resolver = require(Utils.Resolver)
local Storage = require(Utils.Storage)

-- types
local TypesFolder = MakwiraFolder.Types
local MapTypes = require(TypesFolder.Map)
local Values = require(TypesFolder.Values)

-- only for studio
assert(
    RunService:IsServer() and RunService:IsStudio(),
    `You can use Makwira only in Roblox Studio commandbar in Edit mode.`
)

-- packages setup
local Packages = Storage

-- lock files
local Lock = require(Utils.Lock)

-- makwira
local Makwira = {}

function Makwira.Install(Package: string | Instance, Version: string?)
    assert(
        typeof(Package) == "string" or (typeof(Package) == "Instance" and Package:IsA("Folder")),
        "Can install only package with `string` or `Folder` Package argument."
    )

    local Map: MapTypes.Index = Resolver.ResolvePackage(Package, Version)

    print(`Fetched: {Map.name}@{Map["$version"]}`)

    assert((Packages.Store :: Folder):FindFirstChild(Map.name) == nil, `This package is already installed.`)

    print(`Adding {Map.name} to packages lock...`)
    Lock.AddToLock(Map.name, if typeof(Package) == "string" then `{Package}@^{Map["$version"]}` else Package)

    print(`Syncing...`)
    Makwira.Sync()
end

function Makwira.Uninstall(Package: string)
    assert(
        typeof(Package) == "string",
        "Can uninstall only package with `string` Package argument."
    )

    assert((Packages.Store :: Folder):FindFirstChild(Package) ~= nil, `This package is not installed.`)

    print(`Removing {Package} from packages lock...`)
    Lock.RemoveFromLock(Package)

    print(`Syncing...`)
    Makwira.Sync()
end

function Makwira.Sync()
    print("Starting sync...")

    local LockData = Lock.ReadLock()
    local InstalledPackages: {[string]: boolean} = {}

    local function CollectInstalled(Folder: Folder)
        for _, Child in Folder:GetChildren() do
            InstalledPackages[Child.Name] = true
        end
    end
    CollectInstalled(Packages.ClientOrAny)
    CollectInstalled(Packages.Server)

    print("Finding differences...")
    local Diffs: {[string]: "Add" | "Remove"} = {}

    for Alias in LockData do
        if not InstalledPackages[Alias] then
            Diffs[Alias] = "Add"
        end
    end
    for Alias in InstalledPackages do
        if not LockData[Alias] then
            Diffs[Alias] = "Remove"
        end
    end

    for PackageName, Action in Diffs do
        if Action == "Remove" then
            print(`Uninstalling {PackageName}...`)

            local Package = PackageName

            assert(
                typeof(Package) == "string",
                "Can uninstall only package with `string` Package identifier."
            )

            print(`Collecting uninstall targets for {Package}...`)

            local PackageProxyEntity : ModuleScript = Packages.Store:FindFirstChild(Package) :: ModuleScript
            assert(PackageProxyEntity ~= nil, "Can uninstall only installed package.")

            local PackageEntity : Folder = (Packages.ClientOrAny:FindFirstChild(Package) or Packages.Server:FindFirstChild(Package)) :: Folder
            assert(PackageEntity ~= nil, "Can uninstall only installed package.")
            
            if (PackageEntity:GetAttribute(Constants.Attributes.Dependencies) ~= nil) then
                print(`Collecting dependencies to uninstall for {Package}...`)

                local DependenciesToUninstall : {string} = HTTPService:JSONDecode(PackageEntity:GetAttribute(Constants.Attributes.Dependencies))

                local function FilterUsedDependencies(PackagesStore : Folder)
                    for _, StorePackage : Folder in PackagesStore:GetChildren() do
                        if StorePackage:IsA("Folder") and StorePackage.Name ~= Package then
                            if (StorePackage:GetAttribute(Constants.Attributes.Dependencies) ~= nil) then
                                local Dependencies : {string} = HTTPService:JSONDecode(StorePackage:GetAttribute(Constants.Attributes.Dependencies))

                                for _, Dependency : string in Dependencies do
                                    local FoundIndex = table.find(DependenciesToUninstall, Dependency)
                                    if FoundIndex then
                                        table.remove(DependenciesToUninstall, FoundIndex)
                                    end
                                end
                            end
                        end
                    end
                end

                FilterUsedDependencies(Packages.ClientOrAny)
                FilterUsedDependencies(Packages.Server)

                if #DependenciesToUninstall > 0 then
                    print(`Removing {#DependenciesToUninstall} dependenc{if #DependenciesToUninstall == 1 then "y" else "ies"}...`)
                    
                    PackageEntity:SetAttribute(Constants.Attributes.Dependencies, nil)
                    
                    local TargetsToUninstall = table.clone(DependenciesToUninstall)
                    for _, DependencyToUninstall in TargetsToUninstall do
                        local Success, Err = pcall(function ()
                            Lock.RemoveFromLock(DependencyToUninstall)
                        end)
                        if not Success then
                            warn(`WARNING!! Unable to uninstall dependency {DependencyToUninstall}: {Err}.`)
                            continue
                        end
                    end
                end
            end

            print(`Uninstalling {Package}...`)
            PackageEntity:Destroy()
            PackageProxyEntity:Destroy()

            print(`Successfully uninstalled {Package}!`)
        end
    end
    for PackageName, Action in Diffs do
        if Action == "Add" then
            print(`Installing {PackageName}...`)

            local PackageSpec: any = LockData[PackageName]
            assert(
                typeof(PackageSpec) == "string" or (typeof(PackageSpec) == "Instance" and PackageSpec:IsA("Folder")),
                "Can install only package with `string` or `Folder` Package specification."
            )

            local Package: string | Instance
            local Version: string?

            if typeof(PackageSpec) == "string" then
                local ParsedPackage, ParsedVersion = PackageSpec:match("^(.+)@([^@]+)$")
                Package = ParsedPackage or PackageSpec
                Version = ParsedVersion
            else
                Package = PackageSpec
            end

            local Map: MapTypes.Index, PackageIndex: string | Instance = Resolver.ResolvePackage(Package, Version)

            print(`Fetched: {Map.name}@{Map["$version"]}`)

            local TargetFolder: Folder = (if Map["$env"] == "server" then Packages.Server else Packages.ClientOrAny) :: Folder

            assert(TargetFolder:FindFirstChild(Map.name) == nil, `This package is already installed.`)

            local PackageProxyEntity: ModuleScript = Instance.new("ModuleScript")
            PackageProxyEntity.Name = Map.name

            local PackageEntity: Folder = Instance.new("Folder")
            PackageEntity.Name = Map.name
            PackageEntity:SetAttribute(Constants.Attributes.Version, Map["$version"])

            if
                Map["$dependencies"] ~= nil
                and typeof(Map["$dependencies"]) == "table"
                and next(Map["$dependencies"]) ~= nil
            then
                print(`Installing dependencies...`)

                local Dependencies = Resolver.ResolveGraph(Package, Version)
                local DependenciesList : {string} = {}

                for DependencyName, Dependency in Dependencies do
                    if DependencyName ~= Map.name then
                        if (Packages.Store :: Folder):FindFirstChild(DependencyName) == nil then
                            Makwira.Install(Dependency.Source, Dependency.Version)
                            table.insert(DependenciesList, DependencyName)
                        end
                    end
                end

                if #DependenciesList > 0 then
                    PackageEntity:SetAttribute(Constants.Attributes.Dependencies, HTTPService:JSONEncode(DependenciesList))
                end
            end

            print(`Packing {Map.name}...`)

            local EntryEntity: Instance

            local function LinkPropertiesToInstance(Properties: {[string]:Values.Any}, TargetInstance: Instance)
                for PropertyName: string, PropertyValue: Values.Any in Properties do
                    local ValType: string, Val: any = Converter.AsNative(PropertyValue)
                    if ValType == "Pointer" then
                        Val = (Val :: ((Instance) -> Instance))(PackageEntity)
                    end

                    local Success, Err = pcall(function()
                        if PropertyName == "Attributes" then
                            for AttributeName: string, AttributeValue: Values.Any in Val do
                                local ValType: string, Val: any = Converter.AsNative(AttributeValue)
                                if ValType == "Pointer" then
                                    Val = (Val :: ((Instance) -> Instance))(PackageEntity)
                                end

                                TargetInstance:SetAttribute(AttributeName, Val)
                            end
                        elseif PropertyName == "Tags" then
                            for _, Tag: string in Val do
                                TargetInstance:AddTag(Tag)
                            end
                        else
                            TargetInstance[PropertyName] = Val
                        end
                    end)

                    if not Success then
                        warn(`WARNING! Unable to set {PropertyName} for {TargetInstance.Name}: {Err}`)
                        continue
                    end
                end
            end

            local function Proxy(
                Name: string,
                Target: MapTypes.InstanceDescriptor,
                Index: typeof(PackageIndex)?,
                Parent: Instance?
            )
                local CurrentParent = Parent or PackageEntity
                local CurrentIndex = Index or PackageIndex

                assert(Target["$className"] ~= nil, `"$className" field is required for all instances, but this field doesn't exist in {Name}.`)

                local ProxyEntity = Instance.new(
                    if (
                            (Target["$className"] == "LocalScript" or Target["$className"] == "Script")
                            and Map.emitLegacyScripts == false
                        )
                        then "Script"
                        else Target["$className"],
                    CurrentParent
                )
                ProxyEntity.Name = Name

                if Target["$className"] == "LocalScript" and Map.emitLegacyScripts == false then
                    (ProxyEntity :: Script).RunContext = Enum.RunContext.Client
                elseif Target["$className"] == "Script" and Map.emitLegacyScripts == false then
                    (ProxyEntity :: Script).RunContext = Enum.RunContext.Server
                end

                if
                    Target["$properties"] ~= nil
                    and typeof(Target["$properties"]) == "table"
                    and next(Target["$properties"]) ~= nil
                then
                    LinkPropertiesToInstance(Target["$properties"], ProxyEntity)
                end

                if ProxyEntity:IsA("LuaSourceContainer") then
                    local ScriptClass: string = (
                        if ProxyEntity.ClassName == "Script"
                            then (if ProxyEntity.RunContext == Enum.RunContext.Client then "LocalScript" else "Script")
                            else ProxyEntity.ClassName
                    )
                    local ScriptExt : ".client" | ".server" | "" = if ScriptClass == "LocalScript"
                        then ".client"
                        elseif ScriptClass == "Script" then ".server"
                        else ""

                    if typeof(CurrentIndex) == "Instance" then
                        local Entity: LuaSourceContainer = (CurrentIndex :: Instance):FindFirstChild(ProxyEntity.Name) :: LuaSourceContainer
                        assert(Entity ~= nil, `Unable to get {ProxyEntity.Name} in {(CurrentIndex :: Instance):GetFullName()}`);
                        (ProxyEntity :: LuaSourceContainer & { Source : string }).Source = (Entity :: LuaSourceContainer & { Source : string }).Source
                    elseif typeof(CurrentIndex) == "string" then
                        local Success, Entity = pcall(function()
                            return Fetch.Request({
                                Url = `{CurrentIndex}{ProxyEntity.Name}{ScriptExt}.luau`,
                                Method = "GET",
                            })
                        end)
                        if not Success then
                            warn(
                                `WARNING! Failed to fetch entity {ProxyEntity.Name}: {Entity}. Trying to fetch "init{ScriptExt}.luau"`
                            )
                            Success, Entity = pcall(function()
                                return Fetch.Request({
                                    Url = `{CurrentIndex}{ProxyEntity.Name}/init{ScriptExt}.luau`,
                                    Method = "GET",
                                })
                            end)
                            assert(Success, `Failed to fetch entity {ProxyEntity.Name} as "init{ScriptExt}.luau": {Entity}`)
                            CurrentIndex = `{CurrentIndex}{ProxyEntity.Name}/`
                        end

                        (ProxyEntity :: LuaSourceContainer & { Source : string }).Source = Entity.Body :: string
                    end
                end

                if (Target["$entry"] == true) then
                    EntryEntity = ProxyEntity :: LuaSourceContainer
                end

                for FieldName: string, FieldValue: MapTypes.InstanceDescriptor in Target do
                    if FieldName:sub(1, #"$") ~= "$" then
                        if
                            not (typeof(FieldValue) == "table" and next(FieldValue) ~= nil and FieldValue["$className"] ~= nil)
                        then
                            continue
                        end

                        local NewIndex = CurrentIndex
                        if typeof(NewIndex) == "Instance" then
                            NewIndex = (CurrentIndex :: Instance):FindFirstChild(FieldName)
                            assert(NewIndex ~= nil, `Invalid new index.`)
                        elseif typeof(NewIndex) == "string" then
                            NewIndex = NewIndex .. `{FieldName}/`
                        end

                        Proxy(FieldName, FieldValue, NewIndex, ProxyEntity)
                    end
                end
            end
            
            local Success, Err = pcall(function()
                Proxy("init", Map.tree)
                assert(EntryEntity ~= nil, `This package doesn't include entry point.`)
            end)

            if not Success then
                PackageEntity:Destroy()
                PackageProxyEntity:Destroy()
                error(`Unable to pack package: {Err}`)
            end

            PackageEntity.Parent = TargetFolder
            PackageProxyEntity.Parent = Packages.Store

            PackageProxyEntity.Source =
                `-- this is alias for import {Map.name}\r\n-- just require this\r\nreturn require({Converter.GetSafePath(EntryEntity)})`

            print(`Successfully installed {Map.name}@{Map["$version"]}!`)
        end
    end

    print("Sync complete!")
end

return Makwira