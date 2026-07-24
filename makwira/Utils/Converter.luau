--!strict

local MapTypes = require(script.Parent.Parent.Types.Map)

local Converter = {}

local BASE64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_LOOKUP: { [number]: number } = {}
for i = 1, #BASE64_CHARS do
    B64_LOOKUP[string.byte(BASE64_CHARS, i)] = i - 1
end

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
    -- implemeneted
    "BrickColor", "Color3", "Color3uint8", "Axes",
    "BinaryString", "Face", "Font", "NumberRange",
    "PhysicalProperties", "Ray", "Rect", "UDim",
    "UDim2", "Vector2", "Vector3", "Vector3int16",
    "Enum", "CFrame",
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

function Converter.DescriptorToNativeValue(Descriptor : MapTypes.PropertyDescriptor): any
    assert(not Converter.ValueIsNative(Descriptor), "accepts only property descriptor")

    local ValType : string = next(Descriptor)
    local Val : any = Descriptor[ValType]

    -- following https://rojo.space/docs/v7/properties/

    if ValType == "BrickColor" then return BrickColor.new(Val)
    elseif ValType == "Color3" then return Color3.new(Val[1], Val[2], Val[3])
    elseif ValType == "Color3uint8" then return Color3.fromRGB(Val[1], Val[2], Val[3])
    elseif ValType == "Axes" then
        local AxisEnums = {}
        for _, AxisName in Val do
            table.insert(AxisEnums, Enum.Axis[AxisName])
        end
        return Axes.new(table.unpack(AxisEnums))
    elseif ValType == "BinaryString" then
        return buffer.tostring(Converter.Base64ToBuffer(Val))
    elseif ValType == "Face" then
        local Normals : {Enum.NormalId} = {}
        for _, Normal : string in Val do
            table.insert(Normals, Enum.NormalId[Normal])
        end
        return Faces.new(table.unpack(Normals))
    elseif ValType == "Font" then 
        return Font.new(Val.family, Enum.FontWeight[Val.weight or "Regular"], Enum.FontStyle[Val.style or "Normal"])
    elseif ValType == "NumberRange" then return NumberRange.new(Val[1], Val[2])
    elseif ValType == "PhysicalProperties" then 
        return PhysicalProperties.new(if typeof(Val) == "string" then Enum.Material[Val] else Val)
    elseif ValType == "Ray" then 
        return Ray.new(
            Vector3.new(Val.origin[1], Val.origin[2], Val.origin[3]), 
            Vector3.new(Val.direction[1], Val.direction[2], Val.direction[3])
        )
    elseif ValType == "Rect" then 
        return Rect.new(Vector2.new(Val[1][1], Val[1][2]), Vector2.new(Val[2][1], Val[2][2]))
    elseif ValType == "UDim" then return UDim.new(Val[1], Val[2])
    elseif ValType == "UDim2" then return UDim2.new(Val[1][1], Val[1][2], Val[2][1], Val[2][2])
    elseif ValType == "Vector2" or ValType == "Vector2int16" then return Vector2.new(Val[1], Val[2])
    elseif ValType == "Vector3" or ValType == "Vector3int16" then return Vector3.new(Val[1], Val[2], Val[3])
    elseif ValType == "Enum" then
        if typeof(Val) == "number" then return Val end
        local EnumType, EnumItem = string.match(Val, "([^%.]+)%.([^%.]+)")
        if EnumType and EnumItem and Enum[EnumType] then
            return Enum[EnumType][EnumItem]
        end
        return Val
    elseif ValType == "CFrame" then
        if typeof(Val[1]) == "number" then
            return CFrame.new(table.unpack(Val))
        end

        local Pos = Val.position or {0, 0, 0}
        local Orient = Val.orientation or {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}

        return CFrame.new(
            Pos[1], Pos[2], Pos[3],
            Orient[1][1], Orient[1][2], Orient[1][3],
            Orient[2][1], Orient[2][2], Orient[2][3],
            Orient[3][1], Orient[3][2], Orient[3][3]
        )
    elseif table.find(Converter.SupportedValueDescriptors, ValType) ~= nil then 
        return Val
    else
        warn(`WARNING! not implemented {ValType}. fallback`)
        return Val
    end
end

return Converter