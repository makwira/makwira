--!strict

-- services
local HTTPService = game:GetService("HttpService")

local Fetch = {}

function Fetch.ErrorIfNotAllowedHttpRequests()
    if HTTPService.HttpEnabled ~= true then
        error(`HTTP requests are disabled for this game. Enable HTTP requests to continue.`)
    end
end

function Fetch.Request(Input : {Url:string,Method:string?,Headers:{[string]:any}?,Body:string?,Compress:Enum.HttpCompression?,Timeout:number?}): {Success:boolean,StatusCode:number,StatusMessage:string,Headers:{[string]:string},Body:any}
    Fetch.ErrorIfNotAllowedHttpRequests()
    
    local Success, Result: {Success:boolean,StatusCode:number,StatusMessage:string,Headers:{[string]:string},Body:any} = pcall(function() return HTTPService:RequestAsync(Input) end)

    if not Success then
        error(Result)
    end

    if not Result.Success then
        error(Result.StatusCode .. ` ` .. Result.StatusMessage)
    end

    return Result
end

return Fetch