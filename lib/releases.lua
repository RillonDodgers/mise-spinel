local cmd = require("cmd")
local json = require("json")
local releases = {}

function releases.valid(v)
    return v:match("^%d%d%d%d%.%d%d%.%d%d$") or v:match("^%d%d%d%d%.%d%d%.%d%d%.%d+$")
end

function releases.pages()
    return json.decode(cmd.exec("gh api --paginate --slurp repos/matz/spinel/releases?per_page=100"))
end

function releases.get(v)
    assert(releases.valid(v), "Expected a dated Spinel release")
    return json.decode(cmd.exec("gh api repos/matz/spinel/releases/tags/" .. v))
end

function releases.archive(release)
    local v = release.tag_name
    if release.draft or release.prerelease or not releases.valid(v) then return end
    local name = "spinel-" .. v .. ".tar.xz"
    for _, asset in ipairs(release.assets) do
        if asset.name == name and type(asset.digest) == "string" then
            local sha = asset.digest:match("^sha256:(%x+)$")
            if sha and #sha == 64 then
                return {
                    version = v,
                    url = "https://github.com/matz/spinel/releases/download/" .. v .. "/" .. name,
                    sha256 = sha,
                }
            end
        end
    end
end

return releases
