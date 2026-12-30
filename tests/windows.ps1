$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$version = (mise latest spinel).Trim()
if (!$version) { throw 'No Spinel releases found' }
$tool = "spinel@$version"
mise install $tool
$prefix = (mise where $tool).Trim()
foreach ($name in '.build-source', 'build', 'vendor', 'src', 'Makefile') {
    if (Test-Path (Join-Path $prefix $name)) { throw "Leftover source file $name" }
}
mise exec $tool -- spinel --version
mise exec $tool -- spin --help
$tmp = New-Item -ItemType Directory -Path (Join-Path $env:RUNNER_TEMP (New-Guid))
Push-Location $tmp
try {
    'puts "Hello from Spinel! #{21 * 2}"' | Set-Content -Encoding utf8NoBOM main.rb
    mise exec $tool -- spinel main.rb -o hello.exe
    $output = .\hello.exe
    Write-Host $output
    if ($output -ne 'Hello from Spinel! 42') { throw 'Unexpected output' }
} finally {
    Pop-Location
    Remove-Item -Recurse -Force $tmp
}
