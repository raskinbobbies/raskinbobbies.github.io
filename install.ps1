# Task & Focus - One-line Windows installer (per-user, no admin required)
# Usage:
#   Both (default): irm https://raskinbobbies.github.io/install.ps1 | iex
#   Task only:      irm https://raskinbobbies.github.io/install-task.ps1 | iex
#   Focus only:     irm https://raskinbobbies.github.io/install-focus.ps1 | iex
#
# Verifies every download against the release's SHA256SUMS.txt before running or extracting.

function Install-TaskAndFocus {
    [CmdletBinding()]
    param(
        [ValidateSet('Both', 'Task', 'Focus')]
        [string]$App = 'Both'
    )

    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $headers = @{ 'User-Agent' = 'TaskFocusInstaller' }
    $tempDir = Join-Path $env:TEMP ('TaskFocusInstall-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    function Get-SemVerSortKey([string]$tag) {
        if (-not $tag) { return $null }
        $t = $tag.Trim()
        if ($t.StartsWith('v', [System.StringComparison]::OrdinalIgnoreCase)) { $t = $t.Substring(1) }
        if ($t -notmatch '^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?$') { return $null }
        $maj = [int]$Matches[1]; $min = [int]$Matches[2]; $pat = [int]$Matches[3]
        $pre = $Matches[4]
        $isStable = if ($pre) { 0 } else { 1 }
        $preNum = 0
        if ($pre -and $pre -match '(\d+)$') { $preNum = [int]$Matches[1] }
        return ('{0:D6}.{1:D6}.{2:D6}.{3}.{4:D6}' -f $maj, $min, $pat, $isStable, $preNum)
    }

    function Get-LatestRelease([string]$repo) {
        $raw = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases?per_page=100" -Headers $headers
        $releases = if ($raw -is [System.Array]) { $raw } elseif ($null -ne $raw) { @($raw) } else { @() }
        $best = $null
        $bestKey = $null
        foreach ($r in $releases) {
            if ($r.draft) { continue }
            $key = Get-SemVerSortKey $r.tag_name
            if ($key -and (-not $bestKey -or $key -gt $bestKey)) {
                $best = $r
                $bestKey = $key
            }
        }
        if (-not $best) {
            throw "No valid releases found for $repo."
        }
        return $best
    }

    function Assert-Sha256([string]$filePath, [string]$fileName, [string]$sumsPath) {
        $expected = $null
        foreach ($line in (Get-Content -Path $sumsPath)) {
            if ($line -match '^\s*([0-9a-fA-F]{64})\s+\*?(.+?)\s*$') {
                $name = [System.IO.Path]::GetFileName($Matches[2].Trim())
                if ($name -ieq $fileName) {
                    $expected = $Matches[1].ToLowerInvariant()
                    break
                }
            }
        }
        if (-not $expected) {
            throw "SHA256SUMS.txt did not contain an entry for $fileName."
        }
        $actual = (Get-FileHash -Path $filePath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $expected) {
            throw "SHA-256 mismatch for $fileName (expected $expected, got $actual). Aborting."
        }
        Write-Host "  Verified SHA-256 for $fileName" -ForegroundColor Green
    }

    function Download-Asset($release, [string]$pattern, [string]$destDir) {
        $asset = $release.assets | Where-Object { $_.name -like $pattern } | Select-Object -First 1
        if (-not $asset) {
            throw "Could not find asset matching '$pattern' in release $($release.tag_name)."
        }
        $dest = Join-Path $destDir $asset.name
        Write-Host "  Downloading $($asset.name) ($($release.tag_name))..."
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $dest -Headers $headers -UseBasicParsing
        return @{ Path = $dest; Name = $asset.name }
    }

    function Get-NormalizedVersion([string]$v) {
        if (-not $v) { return $null }
        $clean = ($v -split '\+')[0].Trim()
        if ($clean -and -not $clean.StartsWith('v', [System.StringComparison]::OrdinalIgnoreCase)) {
            $clean = 'v' + $clean
        }
        return $clean.ToLowerInvariant()
    }

    function Get-InstalledVersion([string]$exePath, [string]$versionFile) {
        if (Test-Path $exePath) {
            try {
                $pv = (Get-Item $exePath).VersionInfo.ProductVersion
                $norm = Get-NormalizedVersion $pv
                if ($norm -and $norm -ne 'v0.1.0' -and $norm -ne 'v1.0.0') { return $norm }
            } catch { }
        }
        if ($versionFile -and (Test-Path $versionFile)) {
            try {
                return Get-NormalizedVersion (Get-Content -Path $versionFile -Raw)
            } catch { }
        }
        return $null
    }

    try {
        $force = ($env:TASK_FOCUS_FORCE -eq '1')

        if ($App -in @('Both', 'Task')) {
            Write-Host ''
            Write-Host '==> Checking Task...' -ForegroundColor Cyan
            $rel = Get-LatestRelease 'raskinbobbies/task-app'
            $taskExe = Join-Path $env:LOCALAPPDATA 'Programs\Task\Task.exe'
            $installed = Get-InstalledVersion $taskExe $null
            $latest = Get-NormalizedVersion $rel.tag_name

            if (-not $force -and $installed -and $installed -eq $latest) {
                Write-Host "  Task $($rel.tag_name) is already installed (skipping download)." -ForegroundColor Green
            } else {
                $exe = Download-Asset $rel 'TaskSetup-*.exe' $tempDir
                $sums = Download-Asset $rel 'SHA256SUMS.txt' $tempDir
                Assert-Sha256 $exe.Path $exe.Name $sums.Path

                Write-Host '  Running silent per-user installer...'
                $proc = Start-Process -FilePath $exe.Path -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /CLOSEAPPLICATIONS' -PassThru
                $proc.WaitForExit()
                if ($proc.ExitCode -ne 0) {
                    throw "Task installer exited with code $($proc.ExitCode)."
                }
                Write-Host "  Task $($rel.tag_name) installed." -ForegroundColor Green
            }
        }

        if ($App -in @('Both', 'Focus')) {
            Write-Host ''
            Write-Host '==> Checking Focus...' -ForegroundColor Cyan
            $rel = Get-LatestRelease 'raskinbobbies/focus-app'
            $installDir = Join-Path $env:LOCALAPPDATA 'Programs\Focus'
            $focusExe = Join-Path $installDir 'Focus.exe'
            $verFile = Join-Path $installDir '.version'
            $installed = Get-InstalledVersion $focusExe $verFile
            $latest = Get-NormalizedVersion $rel.tag_name

            if (-not $force -and $installed -and $installed -eq $latest) {
                Write-Host "  Focus $($rel.tag_name) is already installed (skipping download)." -ForegroundColor Green
            } else {
                $zip = Download-Asset $rel 'Focus-win-x64.zip' $tempDir
                $sums = Download-Asset $rel 'SHA256SUMS.txt' $tempDir
                Assert-Sha256 $zip.Path $zip.Name $sums.Path

                $stageDir = Join-Path $tempDir 'focus-stage'
                Expand-Archive -Path $zip.Path -DestinationPath $stageDir -Force

                # Stop running Focus processes cleanly so binaries can be replaced.
                foreach ($procName in @('Focus', 'FocusHelper')) {
                    Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
                }
                Start-Sleep -Milliseconds 400

                New-Item -ItemType Directory -Path $installDir -Force | Out-Null
                Copy-Item -Path (Join-Path $stageDir '*') -Destination $installDir -Recurse -Force
                Set-Content -Path $verFile -Value $rel.tag_name -Encoding Ascii -NoNewline

                if (Test-Path $focusExe) {
                    $startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
                    $lnkPath = Join-Path $startMenuDir 'Focus.lnk'
                    $ws = New-Object -ComObject WScript.Shell
                    $sc = $ws.CreateShortcut($lnkPath)
                    $sc.TargetPath = $focusExe
                    $sc.WorkingDirectory = $installDir
                    $sc.Description = 'Focus - workspace companion for Windows'
                    $sc.Save()
                }
                Write-Host "  Focus $($rel.tag_name) installed to $installDir (Start Menu shortcut created)." -ForegroundColor Green
            }
        }

        Write-Host ''
        Write-Host 'All done! Future updates happen inside each app (Settings -> Updates).' -ForegroundColor Green
    }
    finally {
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if (-not $env:TASK_FOCUS_SKIP_AUTO_RUN) {
    $appArg = if ($env:TASK_FOCUS_INSTALL_APP) { $env:TASK_FOCUS_INSTALL_APP } else { 'Both' }
    Install-TaskAndFocus -App $appArg
}
