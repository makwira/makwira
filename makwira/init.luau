--!strict

-- makwira

-- services
local HTTPService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local InsertService = game:GetService("InsertService")
local LogService = game:GetService("LogService")

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira
local Utils = MakwiraFolder.Utils
local Constants = require(Utils.Constants)
local Fetch = require(Utils.Fetch)
local Converter = require(Utils.Converter)
local Resolver = require(Utils.Resolver)

-- types
local TypesFolder = MakwiraFolder.Types
local MapTypes = require(TypesFolder.Map)

-- only for studio
assert(
	RunService:IsServer() and RunService:IsStudio(),
	`You can use Makwira only in Roblox Studio commandbar in Edit mode.`
)

-- packages setup
local Packages = {
	Server = game.ServerScriptService:FindFirstChild(Constants.Names.PackagesFolder) :: Folder?,
	ClientOrAny = game.ReplicatedStorage:FindFirstChild(Constants.Names.PackagesFolder) :: Folder?,
	Store = game:FindFirstChild(Constants.Names.PackagesFolder) :: Folder?,
}

if Packages.Server == nil then
	local _f = Instance.new("Folder")
	_f.Name = Constants.Names.PackagesFolder
	_f.Parent = game.ServerScriptService
	Packages.Server = _f
end
if Packages.ClientOrAny == nil then
	local _f = Instance.new("Folder")
	_f.Name = Constants.Names.PackagesFolder
	_f.Parent = game.ReplicatedStorage
	Packages.ClientOrAny = _f
end
if Packages.Store == nil then
	local _f = Instance.new("Folder")
	_f.Name = Constants.Names.PackagesFolder
	_f.Parent = game
	Packages.Store = _f
end

-- makwira
local Makwira = {}

function Makwira.Install(Package: string | Instance, Version: string?)
	assert(
		typeof(Package) == "string" or (typeof(Package) == "Instance" and Package:IsA("Folder")),
		"Can install only package with `string` or `Folder` Package argument."
	)

	local Map: MapTypes.Index, PackageIndex: string | Instance = Resolver.ResolvePackage(Package, Version)

	assert(Packages.Store:FindFirstChild(Map.name) == nil, `This package is already installed.`)

	local TargetFolder: Folder = if Map["$env"] == "server" then Packages.Server else Packages.ClientOrAny

	assert(TargetFolder:FindFirstChild(Map.name) == nil, `This package is already installed.`)

	if
		Map["$dependencies"] ~= nil
		and typeof(Map["$dependencies"]) == "table"
		and next(Map["$dependencies"]) ~= nil
	then
		print(`Installing dependencies...`)

		local Dependencies = Resolver.ResolveGraph(Package, Version)

		for DependencyName, Dependency in Dependencies do
			if DependencyName ~= Map.name then
				Makwira.Install(Dependency.Source, Dependency.Version)
			end
		end
	end

	print(`Packing {Map.name}...`)

	local PackageProxyEntity: ModuleScript = Instance.new("ModuleScript", Packages.Store)
	PackageProxyEntity.Name = Map.name

	local PackageEntity: Folder = Instance.new("Folder", TargetFolder)
	PackageEntity.Name = Map.name

	local function Proxy(
		Name: string,
		Target: MapTypes.InstanceDescriptor,
		Index: typeof(PackageIndex)?,
		Parent: Instance?
	)
		local CurrentParent = Parent or PackageEntity
		local CurrentIndex = Index or PackageIndex

		assert(Target["$className"] ~= nil, `"$className" field is required for all instances.`)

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
			for PropertyName: string, PropertyValue: any | MapTypes.PropertyDescriptor in Target["$properties"] do
				local Val: any = if not Converter.ValueIsNative(PropertyValue)
					then Converter.DescriptorToNativeValue(PropertyValue)
					else PropertyValue

				local Success, Err = pcall(function()
					if PropertyName == "Attributes" then
						for AttributeName: string, AttributeValue: any | MapTypes.PropertyDescriptor in Val do
							local Val: any = if not Converter.ValueIsNative(AttributeValue)
								then Converter.DescriptorToNativeValue(AttributeValue)
								else AttributeValue

							ProxyEntity:SetAttribute(AttributeName, Val)
						end
					else
						ProxyEntity[PropertyName] = Val
					end
				end)

				if not Success then
					warn(`WARNING! Unable to set {PropertyName} for {Name}: {Err}`)
					continue
				end
			end
		end

		if ProxyEntity:IsA("LuaSourceContainer") then
			local ScriptClass: string = (
				if ProxyEntity.ClassName == "Script"
					then (if ProxyEntity.RunContext == Enum.RunContext.Client then "LocalScript" else "Script")
					else ProxyEntity.ClassName
			)
			local ScriptExt = if ScriptClass == "LocalScript"
				then ".client"
				elseif ScriptClass == "Script" then ".server"
				else ""

			if typeof(CurrentIndex) == "Instance" then
				local Entity: LuaSourceContainer = CurrentIndex:FindFirstChild(ProxyEntity.Name) :: LuaSourceContainer
				assert(Entity ~= nil, `Unable to get {ProxyEntity.Name} in {CurrentIndex:GetFullName()}`);
				(ProxyEntity :: LuaSourceContainer).Source = Entity.Source
			elseif typeof(CurrentIndex) == "string" then
				local Success, Entity = pcall(function()
					return Fetch({
						Url = `{CurrentIndex}{ProxyEntity.Name}{ScriptExt}.luau`,
						Method = "GET",
					})
				end)
				if not Success then
					warn(
						`WARNING! Failed to fetch entity {ProxyEntity.Name}: {Entity}. Trying to fetch "init{ScriptExt}.luau"`
					)
					Success, Entity = pcall(function()
						return Fetch({
							Url = `{CurrentIndex}{ProxyEntity.Name}/init{ScriptExt}.luau`,
							Method = "GET",
						})
					end)
					assert(Success, `Failed to fetch entity {ProxyEntity.Name} as "init{ScriptExt}.luau": {Entity}`)
				end

				(ProxyEntity :: LuaSourceContainer).Source = Entity
			end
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
					NewIndex = CurrentIndex[FieldName]
				elseif typeof(NewIndex) == "string" then
					NewIndex = NewIndex .. `{FieldName}/`
				end

				Proxy(FieldName, FieldValue, NewIndex, ProxyEntity)
			end
		end
	end

	Proxy(Map.name, Map.tree)

	PackageProxyEntity.Source =
		`-- this is alias for import {Map.name}\r\n-- just require this\r\nreturn require(game.{PackageEntity:GetFullName()}["init.luau"])`

	print(`Successfully installed {Map.name}@{Map["$version"]}!`)
end

return Makwira
