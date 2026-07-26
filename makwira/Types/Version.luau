--!strict

export type Version = {
    version : string,
    location : ({ url: string } | { branchortag: string })?,
}
export type Versions = {
    Version
}

return nil