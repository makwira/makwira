--!strict

local Resolver = {}

-- services
local HTTPService = game:GetService("HttpService")
local InsertService = game:GetService("InsertService")

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira
local Utils = MakwiraFolder.Utils
local Constants = require(Utils.Constants)
local SemVer = require(Utils.SemVer)
local Fetch = require(Utils.Fetch)

-- types
local TypesFolder = MakwiraFolder.Types
local MapTypes = require(TypesFolder.Map)
local VersionTypes = require(TypesFolder.Version)

export type DependencyGraph = { [string]: { Version: string, Source: string | Instance } }

-- map, packageindex
function Resolver.ResolvePackage(Package: string | Instance, Version: string?): (MapTypes.Index, string | Instance)
	local PackageIndex: string | Instance
	local PackageID: string
	local SelectedVersion = (if Version == "latest" or Version == nil then "*0.0.0" else Version)

	assert(
		typeof(Package) == "string" or (typeof(Package) == "Instance" and Package:IsA("Folder")),
		"Can resolve only package with `string` or `Folder` Package argument."
	)

	if typeof(Package) == "string" then
		local PackageParts = (Package :: string):split("@")
		local InstallSource, PackageRemoteID = PackageParts[1], PackageParts[2]

		assert(InstallSource ~= nil and PackageRemoteID ~= nil, "Invalid package selector. Expected selector like `github@my/pkg`.")

		PackageID = PackageRemoteID

		assert(InstallSource == "github" or InstallSource == "roblox", `Install source can be only "github" or "roblox".`)

		if InstallSource == "github" then
			PackageIndex = `https://raw.githubusercontent.com/{PackageID}/main/`

			local Success, RawVersions = pcall(function()
				return Fetch.Request({
					Url = `{PackageIndex}{Constants.Names.Versions}`,
					Method = "GET",
				})
			end)
			assert(Success, `Unable to fetch versions: {RawVersions}`)
			local Versions : VersionTypes.Versions = HTTPService:JSONDecode(RawVersions.Body) :: VersionTypes.Versions
			
			local FoundVersion : VersionTypes.Version
			for _, Version : VersionTypes.Version in Versions do
				if SemVer.GivenSemversIsCompatible(Version.version, SelectedVersion) and (FoundVersion == nil or (FoundVersion ~= nil and SemVer.CompareGivenSemvers(Version.version, (FoundVersion :: VersionTypes.Version).version) == ">")) then
					FoundVersion = Version
				end
			end
			assert(FoundVersion ~= nil, `No compatible versions of {PackageID} for version {SelectedVersion}.`)

			if FoundVersion.location == nil then
				PackageIndex = `https://raw.githubusercontent.com/{PackageID}/v{FoundVersion.version}/`
			elseif FoundVersion.location ~= nil and typeof(FoundVersion.location) == "table" and next(FoundVersion.location) ~= nil then
				if FoundVersion.location.url ~= nil then
					PackageIndex = if FoundVersion.location.url:sub(-1) == "/" then FoundVersion.location.url else FoundVersion.location.url .. "/"
				elseif FoundVersion.location.branchortag ~= nil then
					PackageIndex = `https://raw.githubusercontent.com/{PackageID}/{FoundVersion.location.branchortag}/`
				end
			end
		elseif InstallSource == "roblox" then
			local SourceModel = InsertService:LoadAsset(tonumber(PackageID) :: number)
			PackageIndex = SourceModel
		end
	elseif typeof(Package) == "Instance" then
		PackageIndex = Package
	end

	local Map: MapTypes.Index
	if typeof(PackageIndex) == "Instance" then
		local MapFile = (PackageIndex :: Instance):FindFirstChild(Constants.Names.Map)

		assert(MapFile ~= nil, `Cannot find {Constants.Names.Map} map.`)

		Map = require(MapFile) :: MapTypes.Index
	elseif typeof(PackageIndex) == "string" then
		local Success, RawMap = pcall(function()
			return Fetch.Request({
				Url = `{PackageIndex}{Constants.Names.Map}`,
				Method = "GET",
			})
		end)
		assert(Success, `Unable to fetch map: {RawMap}`)

		Map = HTTPService:JSONDecode(RawMap.Body) :: MapTypes.Index
	end
	
	assert(Map ~= nil, `Invalid map.`)
	assert(Map["$makwira"] == true, `Invalid map. This map is not a Makwira project.`)

	assert(
		(Map["$version"] ~= nil and typeof(Map["$version"]) == "string")
			and (Map.name ~= nil and typeof(Map.name) == "string")
			and (Map.tree ~= nil and typeof(Map.tree) == "table")
			and (Map["$env"] ~= nil and typeof(Map["$env"]) == "string"),
		`Invalid map structure.`
	)

	if (Map.emitLegacyScripts == nil) then
		Map.emitLegacyScripts = false
	end

	assert(SemVer.GivenSemversIsCompatible(Map["$version"], SelectedVersion), `{SelectedVersion} is not compatible with {Map.name}@{Map["$version"]}.`)

	return Map, PackageIndex
end

function Resolver.ResolveGraph(
	Package: string | Instance, 
	Version: string?, 
	AccumulatedGraph: DependencyGraph?
): DependencyGraph
	local Graph: DependencyGraph = AccumulatedGraph or {}

	local Map = Resolver.ResolvePackage(Package, Version)

	if Graph[Map.name] then
		local ExistingPackage = Graph[Map.name]
		
		if not SemVer.GivenSemversIsCompatible(Map["$version"], ExistingPackage.Version) then
			error(`Dependency version mismatch for {Map.name}! Requested {Map["$version"]}, but {ExistingPackage.Version} is already queued.`)
		end

		return Graph
	end

	Graph[Map.name] = {
		Version = Map["$version"],
		Source = Package,
	}

	if Map["$dependencies"] ~= nil and typeof(Map["$dependencies"]) == "table" and next(Map["$dependencies"]) ~= nil then
		for _, DependencyTargetString: string in Map["$dependencies"] do
			local Parts = DependencyTargetString:split("@")
			local DependencyTarget = `{Parts[1]}@{Parts[2]}`
			local DependencyVersionSelector = Parts[3] or "latest"

			Resolver.ResolveGraph(DependencyTarget, DependencyVersionSelector, Graph)
		end
	end

	return Graph
end

return Resolver