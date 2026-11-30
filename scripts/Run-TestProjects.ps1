param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('net10.0', 'net11.0')]
    [string]$Framework,

    [switch]$UnitOnly
)

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$testRoot = Join-Path $repoRoot 'test'
$unitProjectNames = @(
    'dexih.functions.tests',
    'dexih.functions.tests.async',
    'dexih.functions.builtIn.tests',
    'dexih.functions.financial.tests',
    'dexih.functions.ml.tests',
    'dexih.transforms.tests',
    'dexih.transforms.tests.async'
)

$projects = @(
    Get-ChildItem -LiteralPath $testRoot -Filter '*.csproj' -File -Recurse |
        Sort-Object FullName
)
if ($UnitOnly) {
    $projects = @(
        $projects | Where-Object { $_.Directory.Name -in $unitProjectNames }
    )
}
if ($projects.Count -eq 0) {
    throw "No test projects were selected for $Framework."
}

$runId = [guid]::NewGuid().ToString('N')
$resultsRoot = Join-Path $repoRoot "TestResults\$Framework-$runId"
New-Item -ItemType Directory -Path $resultsRoot -Force | Out-Null
foreach ($project in $projects) {
    $projectResults = Join-Path $resultsRoot $project.BaseName
    New-Item -ItemType Directory -Path $projectResults -Force | Out-Null
    $logger = "trx;LogFileName=$($project.BaseName).trx"
    & dotnet test $project.FullName --configuration Release --framework $Framework `
        --logger $logger --results-directory $projectResults
    if ($LASTEXITCODE -ne 0) {
        throw "Tests failed for $($project.FullName) on $Framework."
    }
}

$testCount = 0
$trxFiles = @(Get-ChildItem -LiteralPath $resultsRoot -Filter '*.trx' -File -Recurse)
foreach ($trxFile in $trxFiles) {
    [xml]$trx = Get-Content -LiteralPath $trxFile.FullName -Raw
    $counters = Select-Xml -Xml $trx `
        -XPath "//*[local-name()='ResultSummary']/*[local-name()='Counters']" |
        Select-Object -First 1
    if ($null -eq $counters) {
        throw "No test counters found in $($trxFile.FullName)."
    }
    $testCount += [int]$counters.Node.GetAttribute('total')
}
if ($testCount -eq 0) {
    throw "No tests ran for $Framework."
}
Write-Host "Executed $testCount tests for $Framework."
