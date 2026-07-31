--!strict

-- Value types
export type TBrickColor = number
export type TColor3 = { number }
export type TColor3uint8 = { number }
export type TAxe = "X" | "Y" | "Z"
export type TAxes = { TAxe }
export type TBinaryString = string
export type TFace = "Top" | "Bottom" | "Left" | "Right" | "Front" | "Back"
export type TFaces = { TFace }
export type TFont = { family: string, weight: string?, style: string? }
export type TNumberRange = { number }
export type TPhysicalProperties = string | { string } | any
export type TRay = { origin: { number }, direction: { number } }
export type TRect = { { number } }
export type TUDim = { number }
export type TUDim2 = { TUDim }
export type TVector2 = { number }
export type TVector2int16 = TVector2
export type TVector3 = { number }
export type TVector3int16 = TVector3
export type TEnum = number | string
export type TCFrame = { number } | { position: { number }, orientation: { { number } } }
export type TColorSequenceKeypoint = { time: number, color: { number } }
export type TColorSequence = { TColorSequenceKeypoint }
export type TNumberSequenceKeypoint = { time: number, value: number, envelope: number? }
export type TNumberSequence = { TNumberSequenceKeypoint }
export type TPathChild = string | { [string]: TPathChild }
export type TPointer = TPathChild
export type TProtectedString = string
export type TUnsupportedType = any

-- Native and non-native
export type TNonNative = (
	TBrickColor
	| TColor3
	| TColor3uint8
	| TAxes
	| TBinaryString
	| TFaces
	| TFont
	| TNumberRange
	| TPhysicalProperties
	| TRay
	| TVector2
	| TVector2int16
	| TVector3
	| TVector3int16
	| TEnum
	| TCFrame
	| TColorSequence
	| TNumberSequence
	| TPointer
	| TProtectedString
	| TUnsupportedType
)
export type TNative = any
export type TAny = TNonNative | TNative

-- Value types descriptors
export type BrickColor = { BrickColor: TBrickColor }
export type Color3 = { Color3: TColor3 }
export type Color3uint8 = { Color3uint8: TColor3uint8 }
export type Axes = { Axes: TAxes }
export type BinaryString = { BinaryString: TBinaryString }
export type Faces = { Faces: TFaces }
export type Font = { Font: TFont }
export type NumberRange = { NumberRange: TNumberRange }
export type PhysicalProperties = { PhysicalProperties: TPhysicalProperties }
export type Ray = { Ray: TRay }
export type Rect = { Rect: TRect }
export type UDim = { UDim: TUDim }
export type UDim2 = { UDim2: TUDim2 }
export type Vector2 = { Vector2: TVector2 }
export type Vector2int16 = { Vector2int16: TVector2int16 }
export type Vector3 = { Vector3: TVector3 }
export type Vector3int16 = { Vector3int16: TVector3int16 }
export type Enum = { Enum: TEnum }
export type CFrame = { CFrame: TCFrame }
export type ColorSequence = { ColorSequence: TColorSequence }
export type NumberSequence = { NumberSequence: TNumberSequence }
export type Pointer = { Pointer: TPointer }
export type ProtectedString = { ProtectedString: TProtectedString }
export type UnsupportedType = { [string]: TUnsupportedType }

-- Native and non-native
export type NonNative = (
	BrickColor
	| Color3
	| Color3uint8
	| Axes
	| BinaryString
	| Faces
	| Font
	| NumberRange
	| PhysicalProperties
	| Ray
	| Vector2
	| Vector2int16
	| Vector3
	| Vector3int16
	| Enum
	| CFrame
	| ColorSequence
	| NumberSequence
	| Pointer
	| ProtectedString
	| UnsupportedType
)
export type Native = TNative
export type Any = NonNative | Native

return nil
