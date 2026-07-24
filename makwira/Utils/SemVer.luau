--!strict

local SemVer = {}

export type SemverConvert = { 
    Selector: ("SameMajAndMin" | "SameMaj" | "Same" | "Any"), 
    Major: number, 
    Minor: number, 
    Patch: number, 
    Tag: string? 
}

function SemVer.StringToSemver(Input: string): SemverConvert
    local Package: SemverConvert = {
        Selector = "Same", 
        Major = 0,
        Minor = 0,
        Patch = 0
    }
    
    local CleanInput = Input
    if CleanInput:sub(1, 1) == "v" or CleanInput:sub(1, 1) == "V" then
        CleanInput = CleanInput:sub(2)
    end
    
    local FirstChar = CleanInput:sub(1, 1)
    if FirstChar == "~" then
        Package.Selector = "SameMajAndMin"
        CleanInput = CleanInput:sub(2)
    elseif FirstChar == "^" then
        Package.Selector = "SameMaj"
        CleanInput = CleanInput:sub(2)
    elseif FirstChar == "=" then
        Package.Selector = "Same"
        CleanInput = CleanInput:sub(2)
    elseif FirstChar == "*" then
        Package.Selector = "Any"
        CleanInput = CleanInput:sub(2)
    end

    local DashIndex = CleanInput:find("-")
    local VersionStr = CleanInput
    if DashIndex then
        VersionStr = CleanInput:sub(1, DashIndex - 1)
        Package.Tag = CleanInput:sub(DashIndex + 1)
    end

    local Parts = VersionStr:split(".")
    Package.Major = tonumber(Parts[1]) or 0
    Package.Minor = tonumber(Parts[2]) or 0
    Package.Patch = tonumber(Parts[3]) or 0

    return Package
end

function SemVer.CompareGivenSemverConverts(Input1: SemverConvert, Input2: SemverConvert): "<" | ">" | "="
    if Input1.Major > Input2.Major then return ">" end
    if Input1.Major < Input2.Major then return "<" end

    if Input1.Minor > Input2.Minor then return ">" end
    if Input1.Minor < Input2.Minor then return "<" end

    if Input1.Patch > Input2.Patch then return ">" end
    if Input1.Patch < Input2.Patch then return "<" end
    
    if Input1.Tag or Input2.Tag then
        if not Input1.Tag and Input2.Tag then return ">" end
        if Input1.Tag and not Input2.Tag then return "<" end

        local function CompareIdentifiers(id1: string, id2: string): "<" | ">" | "="
            local n1 = tonumber(id1)
            local n2 = tonumber(id2)

            if n1 and n2 then
                if n1 < n2 then return "<" end
                if n1 > n2 then return ">" end
                return "="
            end

            if n1 and not n2 then return "<" end
            if not n1 and n2 then return ">" end

            if id1 < id2 then return "<" end
            if id1 > id2 then return ">" end
            return "="
        end

        local parts1 = (Input1.Tag :: string):split(".")
        local parts2 = (Input2.Tag :: string):split(".")

        local maxLength = math.max(#parts1, #parts2)

        for i = 1, maxLength do
            local p1 = parts1[i]
            local p2 = parts2[i]

            if not p1 then return "<" end
            if not p2 then return ">" end

            local res = CompareIdentifiers(p1, p2)
            if res ~= "=" then return res end
        end
    end

    return "="
end

function SemVer.CompareGivenSemvers(Input1: string, Input2: string): "<" | ">" | "="
    return SemVer.CompareGivenSemverConverts(
        SemVer.StringToSemver(Input1),
        SemVer.StringToSemver(Input2)
    )
end


function SemVer.GivenSemversIsCompatible(Target: string, Source: string): boolean
    local Targ = SemVer.StringToSemver(Target)
    local Src = SemVer.StringToSemver(Source)

    local Comp = SemVer.CompareGivenSemverConverts(Targ, Src)

    if Src.Selector == "Any" then
        return true
    end

    if Comp == "<" then
        return false
    end

    if Src.Selector == "Same" then
        return Comp == "="
    elseif Src.Selector == "SameMajAndMin" then
        return Targ.Major == Src.Major and Targ.Minor == Src.Minor
    elseif Src.Selector == "SameMaj" then
        
        if Src.Major == 0 then
            if Src.Minor == 0 then
                return Targ.Major == 0 and Targ.Minor == 0 and Targ.Patch == Src.Patch
            end
			
            return Targ.Major == 0 and Targ.Minor == Src.Minor
        end
        
        return Targ.Major == Src.Major
    end

    return false
end

return SemVer