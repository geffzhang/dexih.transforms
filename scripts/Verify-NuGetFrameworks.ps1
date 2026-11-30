param(
    [Parameter(Mandatory = $true)]
    [string]$ArtifactsDirectory
)

Add-Type -AssemblyName System.IO.Compression.FileSystem
$artifactPath = (Resolve-Path -LiteralPath $ArtifactsDirectory).Path
$packages = @(Get-ChildItem -LiteralPath $artifactPath -Filter '*.nupkg' -File)
if ($packages.Count -eq 0) {
    throw "No NuGet packages found in $artifactPath."
}

foreach ($package in $packages) {
    $archive = [System.IO.Compression.ZipFile]::OpenRead($package.FullName)
    try {
        $frameworks = @(
            $archive.Entries |
                ForEach-Object {
                    if ($_.FullName -match '^(lib|ref)/(?<tfm>[^/]+)/') {
                        $Matches.tfm
                    }
                } |
                Sort-Object -Unique
        )
        foreach ($framework in @('net10.0', 'net11.0')) {
            if ($framework -notin $frameworks) {
                throw "$($package.Name) does not contain $framework assets."
            }
        }
        $legacyFrameworks = @(
            $frameworks | Where-Object { $_ -match '^(netstandard|netcoreapp)' }
        )
        if ($legacyFrameworks.Count -gt 0) {
            throw "$($package.Name) contains legacy assets: $($legacyFrameworks -join ', ')."
        }

        $nuspecEntry = $archive.Entries |
            Where-Object { $_.FullName.EndsWith('.nuspec') } |
            Select-Object -First 1
        if ($null -eq $nuspecEntry) {
            throw "$($package.Name) has no .nuspec file."
        }
        $reader = [System.IO.StreamReader]::new($nuspecEntry.Open())
        try {
            [xml]$nuspec = $reader.ReadToEnd()
        }
        finally {
            $reader.Dispose()
        }
        $versionNode = Select-Xml -Xml $nuspec `
            -XPath "/*[local-name()='package']/*[local-name()='metadata']/*[local-name()='version']" |
            Select-Object -First 1
        if ($null -eq $versionNode) {
            throw "$($package.Name) has no version in its .nuspec."
        }
        $version = $versionNode.Node.InnerText
        if ($version -notmatch '^2\.0\.\d+(-CI\d{5})?$') {
            throw "$($package.Name) has unexpected package version $version."
        }
        Write-Host "Verified $($package.Name) ($version)."
    }
    finally {
        $archive.Dispose()
    }
}
