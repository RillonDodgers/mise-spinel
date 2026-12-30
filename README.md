# mise-spinel

Install [Spinel](https://github.com/matz/spinel), the Ruby ahead-of-time compiler,
and its project tool `spin` with mise on macOS, Linux or Windows x64.

## Windows x64

Spinel translates Ruby to C. [MSYS2](https://www.msys2.org/) supplies the
GCC compiler that turns that C into a Windows executable, plus the Bash
shell used to build Spinel. Keep MSYS2 installed after setup.

### 1. Install MSYS2 from PowerShell

Windows and mise-managed Ruby don't include MSYS2 by default. You can
keep your existing Ruby. If you use RubyInstaller with Devkit, run
`ridk version` to find its MSYS2 directory and skip the download if present.

Otherwise, install MSYS2 with Windows Package Manager in **PowerShell**.

```powershell
winget install --exact --id MSYS2.MSYS2
```

If you don't have `winget`, download the **x86_64 installer** from
[msys2.org](https://www.msys2.org/), run it, and keep the default
`C:\msys64` location.

### 2. Install the build tools in MSYS2 UCRT64

Open **MSYS2 UCRT64** from the Start menu or launch
`C:\msys64\ucrt64.exe`. UCRT64 selects the 64-bit Windows toolchain.
Run the following commands in that terminal. Start by updating MSYS2.

```sh
pacman -Syu
```

If the update asks to close the terminal, confirm, reopen **MSYS2 UCRT64**,
and [run the update again](https://www.msys2.org/docs/updating/).
Then install the packages used by the Windows CI build.

```sh
pacman -S --needed make diffutils curl tar git mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-openssl
```

Verify that the terminal prints `UCRT64`, `/ucrt64/bin/gcc`, and `/usr/bin/make`.

```sh
echo "$MSYSTEM"
command -v gcc
command -v make
```

### 3. Install Spinel in PowerShell

Switch back to **PowerShell** and open your project directory. Use
[mise](https://mise.jdx.dev/) 2026.12.16 or newer and the
[GitHub CLI](https://cli.github.com/). Run `gh auth login` if needed.

The plugin detects a RubyInstaller Devkit beside Ruby on PATH or the
default `C:\msys64` installation. For a custom location, set the root
directory containing both `usr` and `ucrt64` in the same PowerShell session
before installing. Replace this example path with yours.

```powershell
$env:SPINEL_MSYS2_ROOT = 'D:\Tools\msys64'
```

Skip that variable for the default installation. Run the following commands
to install the plugin and select Ruby and Spinel for the project. If your
project already uses Ruby with Prism, you can skip `mise use ruby@4.1`.

```powershell
mise plugins install vfox:spinel https://github.com/RillonDodgers/mise-spinel.git
mise use ruby@4.1
mise use spinel@latest
mise exec -- spinel --version
```

The first build can take several minutes. To compile and run an existing
`main.rb` from PowerShell, use

```powershell
mise exec -- spinel main.rb -o main.exe
.\main.exe
```

The plugin adds the UCRT64 tools to PATH and sets `SPINEL_SHELL` for
`spin`. [Native Windows support](https://github.com/matz/spinel/blob/master/docs/windows.md)
is community-maintained. Mise's experimental `spinel:owner/repo` backend
is unavailable on Windows.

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
