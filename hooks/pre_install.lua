function PLUGIN:PreInstall(ctx)
    if RUNTIME.osType == "windows" and RUNTIME.archType ~= "amd64" then
        error("Native Spinel requires Windows x64", 0)
    end
    local releases = require("releases")
    local archive = releases.archive(releases.get(ctx.version))
    assert(archive and archive.version == ctx.version, "Missing Spinel archive or SHA-256 for " .. ctx.version)
    return archive
end
