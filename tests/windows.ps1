$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
mise use ruby@4.1
function Get-RubyPath {
    (mise exec -- ruby -rrbconfig -e 'puts File.realpath(RbConfig.ruby)').Trim()
}
$ruby = Get-RubyPath
mise exec -- ruby --version
$version = (mise latest spinel).Trim()
if (!$version) { throw 'No Spinel releases found' }
$tool = "spinel@$version"
mise use $tool
$activeRuby = Get-RubyPath
if ($activeRuby -ne $ruby) {
    throw "Expected $ruby, found $activeRuby after enabling Spinel"
}
$prefix = (mise where $tool).Trim()
foreach ($name in '.build-source', 'build', 'vendor', 'src', 'Makefile') {
    if (Test-Path (Join-Path $prefix $name)) { throw "Leftover source file $name" }
}
mise exec -- spinel --version
mise exec -- spin --help
$tmp = New-Item -ItemType Directory -Path (Join-Path $PWD (New-Guid))
Push-Location $tmp
try {
    'puts "Hello from Spinel! #{21 * 2}"' | Set-Content -Encoding utf8NoBOM main.rb
    mise exec -- spinel main.rb -o hello.exe
    $output = .\hello.exe
    Write-Host $output
    if ($output -ne 'Hello from Spinel! 42') { throw 'Unexpected output' }
} finally {
    Pop-Location
    Remove-Item -Recurse -Force $tmp
}
