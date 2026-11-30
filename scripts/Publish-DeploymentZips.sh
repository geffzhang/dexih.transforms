#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
version="${1:?A package version is required}"
artifact_root="$repo_root/artifacts"
publish_root="$artifact_root/publish"
mkdir -p "$artifact_root" "$publish_root"

projects=(
  dexih.connections.db2
  dexih.connections.excel
  dexih.connections.mongo
  dexih.connections.oracle
)
frameworks=(net10.0 net11.0)
for framework in "${frameworks[@]}"; do
  for project in "${projects[@]}"; do
    output="$publish_root/$project/$framework"
    dotnet publish "$repo_root/src/$project/$project.csproj" \
      --configuration Release --framework "$framework" --output "$output"
    (cd "$output" && zip -qr \
      "$artifact_root/${project}_${version}_${framework}.zip" .)
  done
  for rid in win-x64 linux-x64 osx-x64; do
    output="$publish_root/dexih.functions.ml/$framework/$rid"
    dotnet publish "$repo_root/src/dexih.functions.ml/dexih.functions.ml.csproj" \
      --configuration Release --framework "$framework" --runtime "$rid" --output "$output"
    (cd "$output" && zip -qr \
      "$artifact_root/dexih.functions.ml_${version}_${framework}_${rid}.zip" .)
  done
done
