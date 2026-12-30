function PLUGIN:Available(ctx)
    local cmd = require("cmd")
    local versions = {}
    -- GitHub lists releases newest first, as mise's Available hook expects.
    local rows = cmd.exec([[gh api --paginate 'repos/matz/spinel/releases?per_page=100' --jq '
        .[] | select(.draft == false and .prerelease == false) |
        .tag_name as $v | .published_at as $date |
        select($v | test("^[0-9]{4}[.][0-9]{2}[.][0-9]{2}([.][0-9]+)?$")) |
        .assets[] | select(.name == ("spinel-" + $v + ".tar.xz")) |
        select((.digest // "") | test("^sha256:[0-9a-f]{64}$")) |
        [$v, $date] | @tsv'
    ]])
    for version, date in rows:gmatch("([%d.]+)%s+(%S+)") do
        table.insert(versions, { version = version, created_at = date })
    end
    assert(#versions > 0, "No Spinel release archives found")
    return versions
end
