# Task & Focus - One-line Windows installer (per-user, no admin required)
# Usage:
#   Both (default): irm https://raskinbobbies.github.io/install.ps1 | iex
#   Task only:      irm https://raskinbobbies.github.io/install-task.ps1 | iex
#   Focus only:     irm https://raskinbobbies.github.io/install-focus.ps1 | iex
#
# Verifies every download against the release's SHA256SUMS.txt before running or extracting.
# The one-liner fetches this script from the main branch. To review it first, open
# https://github.com/raskinbobbies/raskinbobbies.github.io/blob/main/install.ps1, pin a commit SHA in the raw URL,
# or download the files yourself from each app's GitHub Releases page.
#
# Environment variables:
#   TASK_FOCUS_FORCE=1          Reinstall even when the installed version already matches the latest release.
#   TASK_FOCUS_INSTALL_APP      Both (default), Task or Focus. Set by install-task.ps1 / install-focus.ps1.
#   TASK_FOCUS_SKIP_AUTO_RUN    Define the function without running it (for testing).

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
        try {
            $raw = Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases?per_page=100" -Headers $headers
        } catch {
            $status = $null
            if ($_.Exception.Response) { try { $status = [int]$_.Exception.Response.StatusCode } catch { } }
            if ($status -eq 403 -or $status -eq 429 -or "$($_.Exception.Message)" -match 'rate limit') {
                $codeNote = if ($status) { "HTTP $status, most likely " } else { '' }
                throw ("GitHub refused the release lookup for $repo (${codeNote}its hourly rate limit for " +
                    "unsigned-in requests). Wait an hour and try again, or download the release yourself from " +
                    "https://github.com/$repo/releases/latest")
            }
            throw ("Could not reach GitHub to look up the latest $repo release: $($_.Exception.Message). " +
                "You can download it yourself from https://github.com/$repo/releases/latest")
        }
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

                # Extract into a staging folder next to the install folder (same volume, so the swap is a rename).
                $programsDir = Split-Path -Parent $installDir
                New-Item -ItemType Directory -Path $programsDir -Force | Out-Null
                $suffix = [guid]::NewGuid().ToString('N').Substring(0, 8)
                $stageDir = Join-Path $programsDir ("Focus.new-" + $suffix)
                $backupDir = Join-Path $programsDir ("Focus.bak-" + $suffix)
                try {
                    Expand-Archive -Path $zip.Path -DestinationPath $stageDir -Force
                } catch {
                    Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
                    throw
                }
                if (-not (Test-Path (Join-Path $stageDir 'Focus.exe'))) {
                    Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
                    throw "The Focus download did not contain Focus.exe. Nothing was changed."
                }

                # Ask Focus to close itself first (it saves its views), then force only what is left.
                $focusWasRunning = [bool](Get-Process -Name 'Focus' -ErrorAction SilentlyContinue)
                if ($focusWasRunning) {
                    Write-Host '  Asking Focus to close...'
                    foreach ($p in @(Get-Process -Name 'Focus' -ErrorAction SilentlyContinue)) {
                        try { [void]$p.CloseMainWindow() } catch { }
                    }
                    $deadline = (Get-Date).AddSeconds(3)
                    while ((Get-Date) -lt $deadline -and (Get-Process -Name 'Focus' -ErrorAction SilentlyContinue)) {
                        Start-Sleep -Milliseconds 200
                    }
                }
                foreach ($procName in @('Focus', 'FocusHelper')) {
                    Get-Process -Name $procName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
                }
                $deadline = (Get-Date).AddSeconds(5)
                while ((Get-Date) -lt $deadline -and (Get-Process -Name 'Focus', 'FocusHelper' -ErrorAction SilentlyContinue)) {
                    Start-Sleep -Milliseconds 200
                }
                if (Get-Process -Name 'Focus', 'FocusHelper' -ErrorAction SilentlyContinue) {
                    Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
                    throw "Focus is still running and could not be stopped. Quit it from the tray and run the installer again."
                }

                # Swap: current -> .bak, stage -> current. Roll back if the second move fails.
                $hadOld = Test-Path $installDir
                if ($hadOld) {
                    try {
                        Move-Item -Path $installDir -Destination $backupDir
                    } catch {
                        Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
                        throw "Could not move the current Focus aside ($($_.Exception.Message)). Close any window using $installDir and try again. Nothing was changed."
                    }
                }
                try {
                    Move-Item -Path $stageDir -Destination $installDir
                } catch {
                    if ($hadOld -and (Test-Path $backupDir) -and -not (Test-Path $installDir)) {
                        Move-Item -Path $backupDir -Destination $installDir
                    }
                    Remove-Item -Path $stageDir -Recurse -Force -ErrorAction SilentlyContinue
                    throw "Could not replace $installDir ($($_.Exception.Message)). The previous Focus was restored."
                }

                $startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
                $lnkPath = Join-Path $startMenuDir 'Focus.lnk'
                $ws = New-Object -ComObject WScript.Shell
                $sc = $ws.CreateShortcut($lnkPath)
                $sc.TargetPath = $focusExe
                $sc.WorkingDirectory = $installDir
                $sc.Description = 'Focus - workspace companion for Windows'
                $sc.Save()
                if (-not (Test-Path $lnkPath)) {
                    throw "Focus was installed to $installDir, but the Start Menu shortcut could not be created."
                }

                Set-Content -Path $verFile -Value $rel.tag_name -Encoding Ascii -NoNewline
                if ($hadOld) { Remove-Item -Path $backupDir -Recurse -Force -ErrorAction SilentlyContinue }
                Write-Host "  Focus $($rel.tag_name) installed to $installDir (Start Menu shortcut created)." -ForegroundColor Green

                if ($focusWasRunning) {
                    Start-Process -FilePath $focusExe -WorkingDirectory $installDir
                    Write-Host '  Relaunched Focus.' -ForegroundColor Green
                }
            }
        }

        Write-Host ''
        Write-Host 'All done! Future updates happen inside each app (Task: Settings -> Updates & Setup; Focus: Settings -> Updates).' -ForegroundColor Green
    }
    finally {
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

if (-not $env:TASK_FOCUS_SKIP_AUTO_RUN) {
    $appArg = if ($env:TASK_FOCUS_INSTALL_APP) { $env:TASK_FOCUS_INSTALL_APP } else { 'Both' }
    Install-TaskAndFocus -App $appArg
}
