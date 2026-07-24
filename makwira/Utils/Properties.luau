--!strict

local HTTPService = game:GetService("HttpService")
local Fetch = require(script.Parent.Fetch)

local Properties = {}
function Properties.GetProperties(ClassName: string): {string}
    local ApiData = {}
    if _G.PropertiesCache == nil then
        local Url = "https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"
        
        local Success, Response = pcall(function()
            return Fetch({ Url = Url, Method = "GET" })
        end)
        
        if not Success then return {} end
        
        ApiData = HTTPService:JSONDecode(Response)
    else
        ApiData = _G.PropertiesCache
    end
    local Properties = {}

    for _, ClassData in ApiData.Classes do
        if ClassData.Name == ClassName then
            for _, Member in ClassData.Members do
                if Member.MemberType == "Property" then
                    table.insert(Properties, Member.Name)
                end
            end
            break
        end
    end

    return Properties
end

return Properties