function PLUGIN:EnvKeys(ctx)
    local file = require("file")
    local keys = { { key = "PATH", value = file.join_path(ctx.path, "bin") } }
    if RUNTIME.osType == "windows" then
        local root = file.read(file.join_path(ctx.path, "msys2-root"))
        table.insert(keys, { key = "PATH", value = root .. "/ucrt64/bin" })
        table.insert(keys, { key = "SPINEL_SHELL", value = root .. "/usr/bin/sh.exe" })
    end
    return keys
end
