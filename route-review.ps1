# Copyright (c) 2016 Akerasoft
# SPDX-License-Identifier: CC-BY-4.0
# Review-copy PCB routing workflow modeled on SNEStoUSB capture-ground.ps1/validate.ps1.
[CmdletBinding()]
param(
    [string]$KiCadCli = 'kicad-cli',
    [string]$PythonExe = '',
    [string]$FreeRoutingExe = 'freeRouting.exe',
    [string]$ExpectedKiCadVersion = '10.0.8',
    [ValidateSet('90','45','any')][string]$Angle = '45',
    [ValidateRange(1,100)][int]$MaxPasses = 30,
    [ValidateRange(0,256)][int]$Threads = 0
)

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$hw = Join-Path $root 'hardware/OpenSNESJoystick'
$helper = Join-Path $root 'validation/kicad-specctra.py'
$requirements = Join-Path $root 'requirements.md'
$sourceBoard = Join-Path $hw 'OpenSNESJoystick.kicad_pcb'
$sourceProject = Join-Path $hw 'OpenSNESJoystick.kicad_pro'
$sourceSchematic = Join-Path $hw 'OpenSNESJoystick.kicad_sch'
$sourceAudit = Join-Path $hw 'pin-net-audit.csv'
$out = Join-Path $root ('validation/route-review-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
$reviewHw = Join-Path $out 'OpenSNESJoystick'
$results = @()
$inputs = @()
$before = @{}
$kicadVersionText = ''
$freeRoutingVersionText = ''
$reviewBoard = ''
$dsn = ''
$ses = ''
$drcExit = -1
$drcViolations = -1
$unconnectedPads = -1
$workflowFailed = $false

New-Item -ItemType Directory -Path $out -Force | Out-Null

function Add-Result([string]$Name, [string]$Status, [string]$Detail) {
    $script:results += [pscustomobject]@{Check=$Name; Status=$Status; Detail=$Detail}
}

function Invoke-Native([string]$Name, [string]$Exe, [string[]]$ArgsList, [string]$LogName) {
    $log = Join-Path $out $LogName
    Add-Content -LiteralPath (Join-Path $out 'commands.txt') ($Name + ': ' + $Exe + ' ' + ($ArgsList -join ' '))
    & $Exe @ArgsList 2>&1 | Out-File -FilePath $log -Encoding utf8
    $code = $LASTEXITCODE
    Add-Content -LiteralPath (Join-Path $out 'commands.txt') ('Exit code: ' + $code)
    return $code
}

function Save-Hashes([string[]]$Paths, [string]$Destination, [string]$Prefix) {
    @($Paths | Sort-Object | ForEach-Object {
        [pscustomobject]@{
            Path = $_.Substring($Prefix.Length).TrimStart([char[]]@('\','/')).Replace('\','/')
            SHA256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $_).Hash.ToLowerInvariant()
        }
    }) | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 -LiteralPath $Destination
}

function Resolve-KiCadPython {
    $candidates = @()
    if ($PythonExe) { $candidates += $PythonExe }

    $cliCommand = Get-Command -Name $KiCadCli -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cliCommand -and $cliCommand.Source) {
        $candidates += (Join-Path (Split-Path -Parent $cliCommand.Source) 'python.exe')
    }
    if ($env:ProgramFiles) {
        $candidates += (Join-Path $env:ProgramFiles 'KiCad/10.0/bin/python.exe')
    }
    if ($env:LOCALAPPDATA) {
        $candidates += (Join-Path $env:LOCALAPPDATA 'Programs/KiCad/10.0/bin/python.exe')
    }
    $pathPython = Get-Command -Name 'python' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($pathPython -and $pathPython.Source) { $candidates += $pathPython.Source }

    foreach ($candidate in @($candidates | Select-Object -Unique)) {
        $resolved = $candidate
        if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
            $command = Get-Command -Name $candidate -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $command) { continue }
            $resolved = $command.Source
        }
        $pythonBin = Split-Path -Parent $resolved
        if ($pythonBin) { $env:PATH = $pythonBin + ';' + $env:PATH }
        & $resolved -c "import pcbnew; print('pcbnew import OK')" 2>&1 |
            Out-File -FilePath (Join-Path $out 'python-probe.log') -Encoding utf8
        if ($LASTEXITCODE -eq 0) { return $resolved }
    }
    throw 'Cannot find Python that imports pcbnew. Pass -PythonExe with KiCad 10 bundled python.exe (normally C:\Program Files\KiCad\10.0\bin\python.exe).'
}

try {
    foreach ($required in @($sourceBoard, $sourceProject, $sourceSchematic, $sourceAudit, $helper, $requirements)) {
        if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
            throw ('Required project file missing: ' + $required)
        }
    }

    $inputs = @(
        Get-ChildItem -LiteralPath $hw -Recurse -File | ForEach-Object FullName
        $requirements
        $PSCommandPath
        $helper
    )
    foreach ($path in $inputs) {
        $before[$path] = (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash
    }
    Save-Hashes $inputs (Join-Path $out 'input-hashes.json') $root
    Copy-Item -LiteralPath $hw -Destination $reviewHw -Recurse
    Copy-Item -LiteralPath $requirements -Destination (Join-Path $out 'requirements.md')
    Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $out 'route-review.ps1')
    Copy-Item -LiteralPath $helper -Destination (Join-Path $out 'kicad-specctra.py')

    $reviewBoard = Join-Path $reviewHw 'OpenSNESJoystick.kicad_pcb'
    $reviewProject = Join-Path $reviewHw 'OpenSNESJoystick.kicad_pro'
    $reviewSchematic = Join-Path $reviewHw 'OpenSNESJoystick.kicad_sch'
    $reviewAudit = Join-Path $reviewHw 'pin-net-audit.csv'
    $dsn = Join-Path $reviewHw 'OpenSNESJoystick.dsn'

    $copyMismatches = @()
    $sourceHardwareFiles = @(Get-ChildItem -LiteralPath $hw -Recurse -File)
    foreach ($sourceFile in $sourceHardwareFiles) {
        $relative = $sourceFile.FullName.Substring($hw.Length).TrimStart([char[]]@('\\','/'))
        $copyFile = Join-Path $reviewHw $relative
        if (-not (Test-Path -LiteralPath $copyFile -PathType Leaf)) {
            $copyMismatches += $relative
        } elseif ((Get-FileHash -Algorithm SHA256 -LiteralPath $sourceFile.FullName).Hash -ne
                  (Get-FileHash -Algorithm SHA256 -LiteralPath $copyFile).Hash) {
            $copyMismatches += $relative
        }
    }
    foreach ($pair in @(
        [pscustomobject]@{Source=$requirements; Destination=(Join-Path $out 'requirements.md')}
        [pscustomobject]@{Source=$PSCommandPath; Destination=(Join-Path $out 'route-review.ps1')}
        [pscustomobject]@{Source=$helper; Destination=(Join-Path $out 'kicad-specctra.py')}
    )) {
        if (-not (Test-Path -LiteralPath $pair.Destination -PathType Leaf)) {
            $copyMismatches += $pair.Destination
        } elseif ((Get-FileHash -Algorithm SHA256 -LiteralPath $pair.Source).Hash -ne
                  (Get-FileHash -Algorithm SHA256 -LiteralPath $pair.Destination).Hash) {
            $copyMismatches += $pair.Destination
        }
    }
    if ($copyMismatches.Count -gt 0) {
        throw ('Review-copy integrity mismatch: ' + ($copyMismatches -join '; '))
    }
    $sourceHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $sourceBoard).Hash
    Add-Result 'Review-copy integrity' 'PASS' ('Byte-identical hardware files: ' + $sourceHardwareFiles.Count + '; workflow inputs also match.')

    $kicadExit = Invoke-Native 'KiCad version' $KiCadCli @('version') 'kicad-version.log'
    if ($kicadExit -ne 0) { throw ('KiCad CLI version command failed: ' + $kicadExit) }
    $kicadVersionText = Get-Content -LiteralPath (Join-Path $out 'kicad-version.log') -Raw
    if ($kicadVersionText -notmatch ('(?<![\d.])' + [regex]::Escape($ExpectedKiCadVersion) + '(?![\d.])')) {
        throw ('Expected KiCad ' + $ExpectedKiCadVersion + '; found: ' + $kicadVersionText.Trim())
    }
    Add-Result 'KiCad version' 'PASS' $kicadVersionText.Trim()

    $python = Resolve-KiCadPython
    $probeExit = Invoke-Native 'KiCad pcbnew Python probe' $python @($helper, 'probe') 'python-probe-helper.log'
    if ($probeExit -ne 0) { throw 'KiCad pcbnew Python helper probe failed; see python-probe-helper.log.' }
    $pythonProbeText = Get-Content -LiteralPath (Join-Path $out 'python-probe-helper.log') -Raw
    if ($pythonProbeText -notmatch [regex]::Escape($ExpectedKiCadVersion)) {
        throw ('The pcbnew Python binding is not KiCad ' + $ExpectedKiCadVersion + ': ' + $pythonProbeText.Trim())
    }
    Add-Result 'KiCad pcbnew Python API' 'PASS' ($python + '; ' + $pythonProbeText.Trim())

    $routerCommand = Get-Command -Name $FreeRoutingExe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($routerCommand -and $routerCommand.Source) {
        $router = $routerCommand.Source
    } elseif (Test-Path -LiteralPath $FreeRoutingExe -PathType Leaf) {
        $router = (Resolve-Path -LiteralPath $FreeRoutingExe).Path
    } else {
        throw ('FreeRouting executable not found: ' + $FreeRoutingExe + '. Install FreeRouting 2.0.2 or pass -FreeRoutingExe.')
    }

    $routerVersionExit = Invoke-Native 'FreeRouting version' $router @('--version') 'freerouting-version.log'
    if ($routerVersionExit -ne 0) { throw 'FreeRouting --version failed; use native FreeRouting 2.0.1 or later.' }
    $freeRoutingVersionText = Get-Content -LiteralPath (Join-Path $out 'freerouting-version.log') -Raw
    if ($freeRoutingVersionText -notmatch '(\d+\.\d+\.\d+)') {
        throw ('Could not parse FreeRouting version: ' + $freeRoutingVersionText.Trim())
    }
    $freeRoutingVersion = [version]$Matches[1]
    if ($freeRoutingVersion -lt [version]'2.0.1') {
        throw ('FreeRouting 2.0.1 or later is required; found ' + $freeRoutingVersionText.Trim())
    }
    Add-Result 'FreeRouting version' 'PASS' $freeRoutingVersionText.Trim()

    $exportExit = Invoke-Native 'Export Specctra DSN' $python @($helper, 'export', '--board', $reviewBoard, '--output', $dsn) 'specctra-export.log'
    if ($exportExit -ne 0 -or -not (Test-Path -LiteralPath $dsn -PathType Leaf)) {
        throw 'Specctra DSN export failed; see specctra-export.log.'
    }
    Add-Result 'Specctra DSN export' 'PASS' ('Created ' + $dsn)

    $routerLogDir = Join-Path $out 'freerouting-logs'
    New-Item -ItemType Directory -Path $routerLogDir -Force | Out-Null
    $routerArgs = @(
        '--autoroute', $dsn,
        '--angle', $Angle,
        '--feature_flags.load_adjacent_files=true',
        '--feature_flags.offline_mode=true',
        ('--router.autorouter.max_passes=' + $MaxPasses),
        ('--logging.file.location=' + $routerLogDir),
        '--cli.progress_format=ndjson'
    )
    if ($Threads -gt 0) { $routerArgs += ('--router.max_threads=' + $Threads) }
    $routerExit = Invoke-Native 'FreeRouting autoroute' $router $routerArgs 'freerouting-console.log'
    $ses = [System.IO.Path]::ChangeExtension($dsn, '.ses')
    if (-not (Test-Path -LiteralPath $ses -PathType Leaf)) {
        $sessions = @(Get-ChildItem -LiteralPath $reviewHw -Filter '*.ses' -File -ErrorAction SilentlyContinue)
        if ($sessions.Count -eq 1) { $ses = $sessions[0].FullName }
    }
    if (-not (Test-Path -LiteralPath $ses -PathType Leaf)) {
        throw 'FreeRouting did not create a Specctra session file; see freerouting-console.log and freerouting-logs.'
    }
    if ($routerExit -eq 0) {
        Add-Result 'FreeRouting autoroute process' 'PASS' $freeRoutingVersionText.Trim()
    } else {
        Add-Result 'FreeRouting autoroute process' 'FAIL' ('Exit code ' + $routerExit + '; session retained for review.')
    }

    $importExit = Invoke-Native 'Import Specctra SES' $python @($helper, 'import', '--board', $reviewBoard, '--session', $ses) 'specctra-import.log'
    if ($importExit -ne 0) { throw 'Specctra SES import failed; see specctra-import.log.' }
    Add-Result 'Specctra SES import' 'PASS' 'Routing imported into the review-copy PCB only.'

    Push-Location $reviewHw
    try {
        $ercReport = Join-Path $out 'erc.rpt'
    $ercExit = Invoke-Native 'Schematic ERC' $KiCadCli @(
        'sch','erc','--severity-all','--severity-exclusions','--exit-code-violations',
        '-o',$ercReport,$reviewSchematic
    ) 'erc.log'
    if ($ercExit -eq 0 -and (Test-Path -LiteralPath $ercReport -PathType Leaf)) {
        Add-Result 'Schematic ERC' 'PASS' 'KiCad ERC returned exit code 0.'
    } else {
        Add-Result 'Schematic ERC' 'FAIL' ('KiCad ERC exit code ' + $ercExit)
    }

    $netlist = Join-Path $out 'netlist.xml'
    $netlistExit = Invoke-Native 'Native schematic netlist export' $KiCadCli @(
        'sch','export','netlist','--format','kicadxml','-o',$netlist,$reviewSchematic
    ) 'netlist.log'
    if ($netlistExit -ne 0 -or -not (Test-Path -LiteralPath $netlist -PathType Leaf)) {
        Add-Result 'Native netlist versus pin audit' 'FAIL' 'Native netlist export failed.'
    } else {
        [xml]$xml = Get-Content -LiteralPath $netlist -Raw
        $expected = @{}
        foreach ($row in (Import-Csv -LiteralPath $reviewAudit)) {
            $key = "$($row.Reference):$($row.Pin)"
            if ($expected.ContainsKey($key)) { throw ('Duplicate expected pin in audit: ' + $key) }
            $expected[$key] = $row.Net
        }
        $actual = @{}
        $sizes = @{}
        foreach ($net in $xml.SelectNodes('/export/nets/net')) {
            $nodes = @($net.SelectNodes('node'))
            foreach ($node in $nodes) {
                $key = "$($node.GetAttribute('ref')):$($node.GetAttribute('pin'))"
                if ($actual.ContainsKey($key)) { throw ('Duplicate native netlist pin: ' + $key) }
                $actual[$key] = $net.GetAttribute('name').TrimStart('/')
                $sizes[$key] = $nodes.Count
            }
        }
        $comparison = @(foreach ($key in ($expected.Keys | Sort-Object)) {
            $want = $expected[$key]
            $got = if ($actual.ContainsKey($key)) { $actual[$key] } else { 'ABSENT' }
            $ok = if ($want -eq 'NC') {
                $got -eq 'ABSENT' -or ($got -like 'unconnected-*' -and $sizes[$key] -eq 1)
            } else {
                $got -ceq $want
            }
            [pscustomobject]@{Pin=$key; Expected=$want; Actual=$got; Status=$(if ($ok) {'PASS'} else {'FAIL'})}
        })
        $comparison | Export-Csv -NoTypeInformation (Join-Path $out 'netlist-comparison.csv')
        $unexpected = @($actual.Keys | Where-Object { -not $expected.ContainsKey($_) })
        $failedPins = @($comparison | Where-Object { $_.Status -ne 'PASS' })
        if ($unexpected.Count -eq 0 -and $failedPins.Count -eq 0 -and $comparison.Count -eq 104) {
            Add-Result 'Native netlist versus pin audit' 'PASS' '104/104 numbered pad assignments match.'
        } else {
            Add-Result 'Native netlist versus pin audit' 'FAIL' (
                'Rows=' + $comparison.Count + '; failed=' + $failedPins.Count + '; unexpected=' + $unexpected.Count
            )
        }
    }

    $drcReport = Join-Path $out 'drc.rpt'
    $drcExit = Invoke-Native 'PCB DRC and schematic parity' $KiCadCli @(
        'pcb','drc','--schematic-parity','--refill-zones','--save-board',
        '--severity-all','--severity-exclusions','--exit-code-violations',
        '-o',$drcReport,$reviewBoard
    ) 'drc.log'
    if (-not (Test-Path -LiteralPath $drcReport -PathType Leaf)) {
        Add-Result 'PCB DRC and schematic parity' 'FAIL' ('DRC report missing; exit code ' + $drcExit)
    } else {
        $drcText = Get-Content -LiteralPath $drcReport -Raw
        if ($drcText -match '(?im)Found\s+(\d+)\s+DRC violations') { $drcViolations = [int]$Matches[1] }
        if ($drcText -match '(?im)Found\s+(\d+)\s+unconnected pads') { $unconnectedPads = [int]$Matches[1] }
        if ($drcExit -eq 0 -and $drcViolations -eq 0 -and $unconnectedPads -eq 0) {
            Add-Result 'PCB DRC and schematic parity' 'PASS' 'Zero DRC violations and zero unconnected pads.'
        } else {
            Add-Result 'PCB DRC and schematic parity' 'FAIL' (
                'Exit=' + $drcExit + '; DRC violations=' + $drcViolations + '; unconnected pads=' + $unconnectedPads
            )
        }
    }

    } finally {
        Pop-Location
    }

    Add-Result 'Manual release gates' 'PENDING' 'Review ignored checks, route quality, 3D fit, harness/polarity, power budget, SNES bench test, and CAM. Not for fabrication.'
}
catch {
    $workflowFailed = $true
    Add-Result 'Routing workflow' 'FAIL' $_.Exception.Message
}
finally {
    if ($inputs.Count -gt 0) {
        $changed = @()
        foreach ($path in $inputs) {
            if ((Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash -ne $before[$path]) {
                $changed += $path
            }
        }
        if ($changed.Count -eq 0) {
            Add-Result 'Active source unchanged' 'PASS' 'All hashed source inputs remain byte-identical.'
        } else {
            Add-Result 'Active source unchanged' 'FAIL' ($changed -join '; ')
        }
    }

    $results | Export-Csv -NoTypeInformation (Join-Path $out 'summary.csv')
    $manifest = [ordered]@{
        source_board_sha256 = if (Test-Path -LiteralPath $sourceBoard -PathType Leaf) { (Get-FileHash -Algorithm SHA256 -LiteralPath $sourceBoard).Hash.ToLowerInvariant() } else { $null }
        review_board = $reviewBoard
        review_board_sha256 = if ($reviewBoard -and (Test-Path -LiteralPath $reviewBoard -PathType Leaf)) { (Get-FileHash -Algorithm SHA256 -LiteralPath $reviewBoard).Hash.ToLowerInvariant() } else { $null }
        dsn = $dsn
        dsn_sha256 = if ($dsn -and (Test-Path -LiteralPath $dsn -PathType Leaf)) { (Get-FileHash -Algorithm SHA256 -LiteralPath $dsn).Hash.ToLowerInvariant() } else { $null }
        ses = $ses
        ses_sha256 = if ($ses -and (Test-Path -LiteralPath $ses -PathType Leaf)) { (Get-FileHash -Algorithm SHA256 -LiteralPath $ses).Hash.ToLowerInvariant() } else { $null }
        kicad_version = $kicadVersionText.Trim()
        freerouting_version = $freeRoutingVersionText.Trim()
        drc_exit = $drcExit
        drc_violations = $drcViolations
        unconnected_pads = $unconnectedPads
        note = 'Review copy only. Active source board is never overwritten. Not approved for fabrication.'
    }
    $manifest | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 (Join-Path $out 'routing-manifest.json')
    $hashFiles = @(Get-ChildItem -LiteralPath $out -Recurse -File | Where-Object {
        $_.FullName -ne (Join-Path $out 'output-hashes.json')
    } | ForEach-Object FullName)
    Save-Hashes $hashFiles (Join-Path $out 'output-hashes.json') $out
}

$results | Format-Table -AutoSize
Write-Host "REVIEW COPY ONLY / NOT FOR FABRICATION. Evidence: $out"
if ($results.Status -contains 'FAIL' -or $workflowFailed) { exit 1 }
exit 0
