# mise-spinel

Install [Spinel](https://github.com/matz/spinel), the Ruby ahead-of-time compiler,
and its project tool `spin` with mise on macOS, Linux or Windows x64.

## Windows x64 prerequisites

Spinel turns Ruby into C, then uses GCC to make a native Windows executable.
[MSYS2](https://www.msys2.org/) provides GCC and the shell used to build
[Spinel's Windows port](https://github.com/matz/spinel/blob/master/docs/windows.md).
Windows does not include MSYS2 by default. If you installed Ruby with
[mise](https://mise.jdx.dev/lang/ruby.html#windows), keep using it. That
installation supplies Ruby without installing a Devkit. Check for an
existing MSYS2 installation with `mise exec -- ridk version` in PowerShell.

1. Install mise 2026.12.16 or newer and the [GitHub CLI](https://cli.github.com/).
   Run `gh auth login` in PowerShell if you haven't signed in.
2. If you already have RubyInstaller with Devkit, check `ridk version` for
   an MSYS2 directory. Otherwise run the [MSYS2 installer](https://www.msys2.org/)
   and keep the default `C:\msys64` location.
3. Open **MSYS2 UCRT64** from the Start menu (or `ucrt64.exe` in that directory).
   UCRT64 selects the 64-bit Windows toolchain. Run this command in that
   terminal to install the tools with MSYS2's package manager.

```sh
pacman -S --needed make diffutils curl tar git mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-openssl
```

The plugin checks for a RubyInstaller Devkit beside Ruby on PATH, then
`C:\msys64`. To select another installation, set `$env:SPINEL_MSYS2_ROOT`
in PowerShell to the directory containing `usr` and `ucrt64` before installing.
Keep MSYS2 installed for compiling programs. Switch back to PowerShell,
open the folder containing your `main.rb`, and run

```powershell
mise plugins install vfox:spinel https://github.com/RillonDodgers/mise-spinel.git
mise use ruby@4.1
mise use spinel@latest
mise exec -- spinel main.rb -o main.exe
.\main.exe
```

The plugin exposes the UCRT64 tools on PATH and sets `SPINEL_SHELL` for
`spin`. The experimental `spinel:owner/repo` backend is unavailable on Windows.

## macOS and Linux

Use a recent mise (tested with 2026.12.16), GNU Make, a C compiler, and
[GitHub CLI](https://cli.github.com/) authenticated with `gh auth login` or
`GH_TOKEN`. On macOS the Xcode Command Line Tools supply make and Clang.
Spinel 2026.12.22.1 runs a Ruby generator that requires Prism during the build.
Check with `ruby -rprism -e 'puts RUBY_VERSION'`. Ruby 3.4+ includes Prism.

Install the plugin once with mise.

```sh
mise plugins install vfox:spinel https://github.com/RillonDodgers/mise-spinel.git
mise ls-remote spinel
```

Then in your Ruby project:

```sh
mise use spinel@latest
mise exec -- spinel --version
mise exec -- spinel hello.rb -o hello
./hello
```

To pin both the build dependency and the compiler in `mise.toml`:

```toml
[tools]
ruby = "3.4"
spinel = "2026.12.22.1"
```

Run `mise install`. If Ruby is already available on PATH, only the Spinel
entry is needed. The plugin declares Ruby as a dependency so mise can install
a configured Ruby first.

## Using the experimental spinel: backend

The [built-in backend](https://mise.jdx.dev/dev-tools/backends/spinel.html)
uses the compiler to build a Ruby CLI from a GitHub repository. The plugin
provides that compiler. Only the backend needs experimental mode.

```toml
[settings]
experimental = true

[tools]
spinel = "2026.12.22.1"

[tools."spinel:tobi/try"]
version = "1.10.1"
tag_prefix = "v"
entrypoint = "try.rb"
```

## How it works

The Lua hooks query stable dated releases with `gh api`, including patch
tags. For each install, mise checks the selected tarball against the SHA-256
reported by GitHub. The official archive bundles Prism and RBS sources.
On Unix the plugin runs `make -j4 install` with the mise version directory as its
prefix, then removes the source and build tree. The installed headers and
runtime libraries remain available for compilation. On Windows it builds `bin/spin` and its compiler and runtime dependencies, keeping the native directory layout without symlinks. No sudo is needed.

## Test

From a local checkout, run `mise plugins link spinel "$PWD"`, then run `tests/smoke.sh` for the latest release or
`tests/smoke.sh 2026.12.22.1` for a specific version. The test checks
discovery, installation, cleanup, PATH, and the output of a compiled Ruby
program. CI runs it on fresh Ubuntu and macOS runners. Windows CI runs `tests/windows.ps1` from PowerShell.
