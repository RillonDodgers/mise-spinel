function PLUGIN:PreInstall(ctx)
    local v = ctx.version
    assert(v:match("^%d%d%d%d%.%d%d%.%d%d$") or v:match("^%d%d%d%d%.%d%d%.%d%d%.%d+$"),
        "Expected a dated Spinel release")
    local name = "spinel-" .. v .. ".tar.xz"
    local cmd = require("cmd")
    local digest = cmd.exec("gh api repos/matz/spinel/releases/tags/" .. v ..
        [[ --jq '.assets[] | select(.name == "]] .. name .. [[") | .digest']])
    local sha = digest:match("^sha256:(%x+)%s*$")
    assert(sha and #sha == 64, "Missing SHA-256 for " .. name)
    return {
        version = v,
        url = "https://github.com/matz/spinel/releases/download/" .. v .. "/" .. name,
        sha256 = sha,
    }
end
