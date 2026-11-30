#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
output_dir="$repo_root/artifacts"
mkdir -p "$output_dir"

projects=(
  src/dexih.transforms/dexih.transforms.csproj
  src/dexih.functions/dexih.functions.csproj
  src/dexih.connections.azure/dexih.connections.azure.csproj
  src/dexih.connections.webservice.restful/dexih.connections.webservice.restful.csproj
  src/dexih.connections.flatfile/dexih.connections.flatfile.csproj
  src/dexih.connections.excel/dexih.connections.excel.csproj
  src/dexih.connections.ftp/dexih.connections.ftp.csproj
  src/dexih.connections.sftp/dexih.connections.sftp.csproj
  src/dexih.connections.mysql/dexih.connections.mysql.csproj
  src/dexih.connections.oracle/dexih.connections.oracle.csproj
  src/dexih.connections.postgressql/dexih.connections.postgressql.csproj
  src/dexih.connections.sqlite/dexih.connections.sqlite.csproj
  src/dexih.connections.sqlserver/dexih.connections.sqlserver.csproj
  src/dexih.connections.db2/dexih.connections.db2.csproj
  src/dexih.functions.builtIn/dexih.functions.builtIn.csproj
  src/dexih.functions.external/dexih.functions.external.csproj
  src/dexih.functions.ml/dexih.functions.ml.csproj
  src/dexih.functions.financial/dexih.functions.financial.csproj
  src/dexih.functions.maths/dexih.functions.maths.csproj
  src/dexih.connections.mongo/dexih.connections.mongo.csproj
  src/dexih.connections.dexih/dexih.connections.dexih.csproj
  src/dexih.connections.github/dexih.connections.github.csproj
)

for project in "${projects[@]}"; do
  dotnet pack "$repo_root/$project" --configuration Release \
    --output "$output_dir" "$@"
done
