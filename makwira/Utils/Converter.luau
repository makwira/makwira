--!strict

-- requirements
local MakwiraFolder = game.ReplicatedStorage.Makwira

-- types
local TypesFolder = MakwiraFolder.Types
local MapTypes = require(TypesFolder.Map)
local Values = require(TypesFolder.Values)

local Converter = {}

local BASE64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_LOOKUP: { [number]: number } = {}
for i = 1, #BASE64_CHARS do
    B64_LOOKUP[string.byte(BASE64_CHARS, i)] = i - 1
end

function Converter.Base64ToBuffer(Base64String: string): buffer
    local CleanStr = Base64String:gsub("[\r\n%s]", "")
    local Length = #CleanStr
    if Length == 0 then
        return buffer.create(0)
    end

    local Padding = 0
    if CleanStr:sub(-1) == "=" then Padding += 1 end
    if CleanStr:sub(-2) == "==" then Padding += 1 end

    local OutLength = math.floor(Length * 3 / 4) - Padding
    local OutBuffer = buffer.create(OutLength)

    local WriteOffset = 0
    local i = 1

    while i <= Length and WriteOffset < OutLength do
        local c1 = string.byte(CleanStr, i)
        local c2 = string.byte(CleanStr, i + 1)
        local c3 = string.byte(CleanStr, i + 2)
        local c4 = string.byte(CleanStr, i + 3)

        local b1 = if c1 then B64_LOOKUP[c1] or 0 else 0
        local b2 = if c2 then B64_LOOKUP[c2] or 0 else 0
        local b3 = if c3 and c3 ~= 61 then B64_LOOKUP[c3] or 0 else 0 -- 61 = '='
        local b4 = if c4 and c4 ~= 61 then B64_LOOKUP[c4] or 0 else 0

        local Chunk = bit32.bor(
            bit32.lshift(b1, 18),
            bit32.lshift(b2, 12),
            bit32.lshift(b3, 6),
            b4
        )

        if WriteOffset < OutLength then
            buffer.writeu8(OutBuffer, WriteOffset, bit32.extract(Chunk, 16, 8))
            WriteOffset += 1
        end
        if WriteOffset < OutLength and c3 and c3 ~= 61 then
            buffer.writeu8(OutBuffer, WriteOffset, bit32.extract(Chunk, 8, 8))
            WriteOffset += 1
        end
        if WriteOffset < OutLength and c4 and c4 ~= 61 then
            buffer.writeu8(OutBuffer, WriteOffset, bit32.extract(Chunk, 0, 8))
            WriteOffset += 1
        end

        i += 4
    end

    return OutBuffer
end

Converter.SupportedValueDescriptors = {
    -- rojo-like
    -- implemeneted by rojo and makwira
    "BrickColor", "Color3", "Color3uint8", "Axes",
    "BinaryString", "Faces", "Font", "NumberRange",
    "PhysicalProperties", "Ray", "Rect", "UDim",
    "UDim2", "Vector2", "Vector2int16","Vector3",
    "Vector3int16", "Enum", "CFrame", "ColorSequence",
    "NumberSequence",
    -- implemented by makwira
    --"Instance",
    "Pointer",
    -- not implemented by rojo and by makwira
    --"Ref", "Region3", "Region3int16", "SharedString",


    -- native or native-like
    "Attributes", "Bool", "Content", "Float32",
    "Float64", "Int32", "Int64", "Tags",
    "String", "ProtectedString",
}

function Converter.ValueIsNative(Input : any): boolean
    if (not (Input ~= nil and typeof(Input) == "table" and next(Input) ~= nil)) then return true end
    if (typeof(Input) == "table" and next(Input) ~= nil) then
        return table.find(Converter.SupportedValueDescriptors, next(Input) :: string) == nil
    end
    return true
end

-- type, value
function Converter.DescriptorToNativeValue(Descriptor : MapTypes.PropertyDescriptor): ("Native" | string, Values.Native | Values.NonNative)
    assert(not Converter.ValueIsNative(Descriptor), "accepts only property descriptor")

    local ValType : string = next(Descriptor :: MapTypes.PropertyDescriptor)
    local Val : Values.TNonNative = Descriptor[ValType]

    -- following https://rojo.space/docs/v7/properties/

    if ValType == "BrickColor" then return ValType, BrickColor.new(Val :: Values.TBrickColor)
    elseif ValType == "Color3" then return ValType, Color3.new(Val[1], Val[2], Val[3])
    elseif ValType == "Color3uint8" then return ValType, Color3.fromRGB(Val[1], Val[2], Val[3])
    elseif ValType == "Axes" then
        local AxisEnums = {}
        for _, AxisName in Val do
            table.insert(AxisEnums, Enum.Axis[AxisName])
        end
        return ValType, Axes.new(table.unpack(AxisEnums))
    elseif ValType == "BinaryString" then
        return ValType, buffer.tostring(Converter.Base64ToBuffer(Val))
    elseif ValType == "Faces" then
        local Normals : {Enum.NormalId} = {}
        for _, Normal : string in Val do
            table.insert(Normals, Enum.NormalId[Normal])
        end
        return ValType, Faces.new(table.unpack(Normals))
    elseif ValType == "Font" then 
        return ValType, Font.new(Val.family, Enum.FontWeight[Val.weight or "Regular"], Enum.FontStyle[Val.style or "Normal"])
    elseif ValType == "NumberRange" then return ValType, NumberRange.new(Val[1], Val[2])
    elseif ValType == "PhysicalProperties" then 
        if typeof(Val) == "string" then
            return ValType, PhysicalProperties.new(Enum.Material[Val])
        elseif typeof(Val) == "table" then
            return ValType, PhysicalProperties.new(Val[1], Val[2], Val[3], Val[4], Val[5])
        end
        return ValType, PhysicalProperties.new(Val)
    elseif ValType == "Ray" then 
        return ValType, Ray.new(
            Vector3.new(Val.origin[1], Val.origin[2], Val.origin[3]), 
            Vector3.new(Val.direction[1], Val.direction[2], Val.direction[3])
        )
    elseif ValType == "Rect" then 
        return ValType, Rect.new(Vector2.new(Val[1][1], Val[1][2]), Vector2.new(Val[2][1], Val[2][2]))
    elseif ValType == "UDim" then return ValType, UDim.new(Val[1], Val[2])
    elseif ValType == "UDim2" then return ValType, UDim2.new(Val[1][1], Val[1][2], Val[2][1], Val[2][2])
    elseif ValType == "Vector2" or ValType == "Vector2int16" then return ValType, Vector2.new(Val[1], Val[2])
    elseif ValType == "Vector3" or ValType == "Vector3int16" then return ValType, Vector3.new(Val[1], Val[2], Val[3])
    elseif ValType == "Enum" then
        if typeof(Val) == "number" then return ValType, Val end
        local EnumType, EnumItem = string.match(Val, "([^%.]+)%.([^%.]+)")
        if EnumType and EnumItem and Enum[EnumType] then
            return ValType, Enum[EnumType][EnumItem]
        end
        return ValType, Val
    elseif ValType == "CFrame" then
        if typeof(Val[1]) == "number" then
            return ValType, CFrame.new(table.unpack(Val :: {number}))
        end

        local Pos = Val.position or {0, 0, 0}
        local Orient = Val.orientation or {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}

        return ValType, CFrame.new(
            Pos[1], Pos[2], Pos[3],
            Orient[1][1], Orient[1][2], Orient[1][3],
            Orient[2][1], Orient[2][2], Orient[2][3],
            Orient[3][1], Orient[3][2], Orient[3][3]
        )
    elseif ValType == "ColorSequence" then
        local KeyPointsArchive : {ColorSequenceKeypoint} = {}

        for _, KeyPoint : Values.TColorSequenceKeypoint in Val.keypoints do
            local _, Color = Converter.DescriptorToNativeValue({Color3=KeyPoint.color})
            table.insert(KeyPointsArchive, ColorSequenceKeypoint.new(KeyPoint.time, Color))
        end

        return ValType, ColorSequence.new(KeyPointsArchive)
    elseif ValType == "NumberSequence" then
        local KeyPointsArchive : {NumberSequenceKeypoint} = {}

        for _, KeyPoint : Values.TNumberSequenceKeypoint in Val.keypoints do
            table.insert(KeyPointsArchive, NumberSequenceKeypoint.new(KeyPoint.time, KeyPoint.value, KeyPoint.envelope or 0))
        end

        return ValType, NumberSequence.new(KeyPointsArchive)
    elseif ValType == "Pointer" then
        local PathParts : {string} = {}
        
        local function RecursiveParsePath(PathParent: string, PathChild: Values.TPathChild)
            table.insert(PathParts, PathParent)

            if typeof(PathChild) == "table" then
                local k, v = next(PathChild)
                if k then RecursiveParsePath(k, v) end
            elseif typeof(PathChild) == "string" then
                table.insert(PathParts, PathChild)
            end
        end

        local startKey, startVal = next(Val)
        if startKey then
            RecursiveParsePath(startKey, startVal)
        end

        return ValType, function(RootInstance: Instance): Instance?
            local Current: Instance? = RootInstance
            for _, PartName in PathParts do
                if not Current then break end
                Current = Current:FindFirstChild(PartName)
            end 
            return Current
        end
    elseif table.find(Converter.SupportedValueDescriptors, ValType) ~= nil then 
        return ValType, Val
    else
        warn(`WARNING! not implemented {ValType}. fallback`)
        return ValType, Val
    end
end

-- Returns value (if native) or converts to native (if descriptor)
-- You may ignore first argument (type)
function Converter.AsNative(Input : any): ("Native" | string, Values.Native | Values.NonNative)
    if not Converter.ValueIsNative(Input) then return Converter.DescriptorToNativeValue(Input)
    else return "Native", Input end
end

function Converter.GetSafePath(Inst: Instance): string
    local Path = {}
    local Current: Instance? = Inst
    while Current and Current ~= game do
        table.insert(Path, 1, `["{Current.Name}"]`)
        Current = Current.Parent
    end
    return "game" .. table.concat(Path, "")
end

return Converter