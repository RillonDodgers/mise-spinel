function PLUGIN:Available(ctx)
    local releases = require("releases")
    local versions = {}
    for _, page in ipairs(releases.pages()) do
        for _, release in ipairs(page) do
            if releases.archive(release) then
                table.insert(versions, { version = release.tag_name, created_at = release.published_at })
            end
        end
    end
    assert(#versions > 0, "No Spinel release archives found")
    return versions
end
