function PLUGIN:PostInstall(ctx)
    if RUNTIME.osType == "windows" then return require("msys2").install(ctx.rootPath) end
    local cmd = require("cmd")
    -- Snapshot the extracted files before creating the build directory.
    -- Installing directly to the final prefix preserves upstream's absolute links.
    cmd.exec([[
        set -eu
        cd "$SPINEL_ROOT"
        test -f Makefile
        if grep -q 'ruby tools/gen_respond_to_tables.rb' Makefile; then
            ruby -rprism -e 'exit' || {
                echo "Spinel needs Ruby with Prism to generate runtime headers. Configure Ruby 3.4+ in mise." >&2
                exit 1
            }
        fi
        set -- ./* ./.[!.]*
        mkdir .build-source
        for item do
            if [ -e "$item" ] || [ -L "$item" ]; then
                mv "$item" .build-source/
            fi
        done
        make -C .build-source -j4 install PREFIX="$PWD"
        rm -rf .build-source
        bin/spinel --version
    ]], { env = { SPINEL_ROOT = ctx.rootPath } })
end
