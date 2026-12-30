local file = require("file")
local cmd = require("cmd")
local msys2 = {}

local function find_root()
    local root = os.getenv("SPINEL_MSYS2_ROOT") or os.getenv("MSYS2_ROOT")
    if not root then
        for dir in (os.getenv("PATH") or ""):gmatch("[^;]+") do
            dir = dir:gsub("\\", "/"):gsub("/+$", "")
            local parent = dir:match("^(.*)/[^/]+$")
            if parent and file.exists(dir .. "/ruby.exe") and file.exists(parent .. "/msys64/usr/bin/bash.exe") then
                root = parent .. "/msys64"
                break
            end
        end
    end
    root = (root or "C:/msys64"):gsub("\\", "/"):gsub("/+$", "")
    if not file.exists(root .. "/usr/bin/bash.exe") or not file.exists(root .. "/ucrt64/bin/gcc.exe") then
        error("Install MSYS2 with UCRT64 GCC or set SPINEL_MSYS2_ROOT to your MSYS2 directory", 0)
    end
    return root
end

function msys2.install(path)
    local root = find_root()
    local opts = {
        shell = { root .. "/usr/bin/bash.exe", "--noprofile", "--norc", "-c" },
        env = { MSYSTEM = "UCRT64", SPINEL_ROOT = path },
    }
    print("Compiling Spinel and spin with MSYS2 UCRT64")
    cmd.exec([[
        set -eu
        export PATH="/ucrt64/bin:/usr/bin:$PATH"
        cd "$(cygpath -u "$SPINEL_ROOT")"
        test -f Makefile
        ruby -rprism -e 'exit'
        shopt -s dotglob
        files=(*)
        mkdir .build-source
        mv -- "${files[@]}" .build-source/
        cd .build-source
        # Older releases redirect GCC probes to NUL, a literal file in MSYS2 sh.
        # Read stdin instead. Spinel's Windows shim maps /dev/null for cmd.exe.
        if grep -qF -- '-x c NUL 2>NUL' src/main.c; then
            sed -i -e 's|-x c NUL 2>NUL|-x c - </dev/null 2>/dev/null|g' \
                   -e 's|const char \*nul = "NUL";|const char *nul = "/dev/null";|' \
                   -e 's|-x c %s 2>%s", cc_cmd, nul, nul|-x c - <%s 2>%s", cc_cmd, nul, nul|' \
                   -e 's|-x c %s >%s 2>\&1", cc_cmd, nul, nul|-x c - <%s >%s 2>\&1", cc_cmd, nul, nul|' src/main.c
        fi
        make -j4 bin/spin
        test -x bin/spinel.exe
        test -x bin/spin.exe
        # Keep upstream's native build layout. The compiler locates its runtime
        # relative to bin/, and MSYS2's ln can copy an exe instead of linking it.
        mv bin lib packages builtins ../
        mkdir -p ../tools/spin
        cp tools/spin/toml.rb ../tools/spin/
        cd ..
        rm -rf .build-source lib/pch
        bin/spinel.exe --version
        printf "%s" "$(cygpath -m /)" > msys2-root
    ]], opts)
end

return msys2
