--!strict

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira
local Utils = MakwiraFolder.Utils
local Constants = require(Utils.Constants)

-- storage
local Packages = {
    Server = game.ServerScriptService:FindFirstChild(Constants.Names.Packages.Folder) :: Folder?,
    ClientOrAny = game.ReplicatedStorage:FindFirstChild(Constants.Names.Packages.Folder) :: Folder?,
    Store = game.ReplicatedStorage:FindFirstChild(Constants.Names.Packages.Index) :: Folder?,
    Lock = game.ReplicatedStorage:FindFirstChild(Constants.Names.Packages.Lock) :: ModuleScript?,
}

if Packages.Server == nil then
    local _f = Instance.new("Folder")
    _f.Name = Constants.Names.Packages.Folder
    _f.Parent = game.ServerScriptService
    Packages.Server = _f
end
if Packages.ClientOrAny == nil then
    local _f = Instance.new("Folder")
    _f.Name = Constants.Names.Packages.Folder
    _f.Parent = game.ReplicatedStorage
    Packages.ClientOrAny = _f
end
if Packages.Store == nil then
    local _f = Instance.new("Folder")
    _f.Name = Constants.Names.Packages.Index
    _f.Parent = game.ReplicatedStorage
    Packages.Store = _f
end
if Packages.Lock == nil then
    local _f = Instance.new("ModuleScript")
    _f.Name = Constants.Names.Packages.Lock
    _f.Parent = game.ReplicatedStorage
    Packages.Lock = _f
end

return Packages