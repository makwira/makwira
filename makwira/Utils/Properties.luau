--!strict

local HTTPService = game:GetService("HttpService")
local Fetch = require(script.Parent.Fetch)

local Properties = {}
function Properties.GetAPIDump(): table
    local ApiData = {}
    if _G.PropertiesCache == nil then
        local Url = "https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json"
        
        local Success, Response = pcall(function()
            return Fetch.Request({ Url = Url, Method = "GET" })
        end)
        
        if not Success then return {} end
        
        ApiData = HTTPService:JSONDecode(Response.Body)
    else
        ApiData = _G.PropertiesCache
    end
    return ApiData
end
function Properties.GetProperty(ClassName: string): {string}
    local ApiData = Properties.GetAPIDump()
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