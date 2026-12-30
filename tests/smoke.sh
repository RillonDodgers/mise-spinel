#!/usr/bin/env bash
set -euo pipefail

version=${1:-latest}
versions=$(mise ls-remote spinel)
printf '%s\n' "$versions"
expected=$version
if [[ $version == latest ]]; then
  expected=$(mise latest spinel)
fi
grep -Fxq "$expected" <<< "$versions"
tool="spinel@$version"
mise install "$tool"
prefix=$(mise where "$tool")
for path in .build-source .github Makefile vendor src build; do
  if [[ -e "$prefix/$path" ]]; then
    echo "Leftover build file: $prefix/$path" >&2
    exit 1
  fi
done
test -x "$prefix/bin/spin"
[[ "$(mise exec "$tool" -- which spinel)" -ef "$prefix/bin/spinel" ]]
mise exec "$tool" -- spinel --version 2>&1 | grep -F "$expected"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/hello.rb" <<'RUBY'
def double(n)
  n * 2
end

puts "Hello from Spinel! #{double(21)}"
RUBY
mise exec "$tool" -- spinel "$tmp/hello.rb" -o "$tmp/hello"
output=$("$tmp/hello")
echo "$output"
test "$output" = 'Hello from Spinel! 42'
