# Copyright (c) 2016 Akerasoft
# SPDX-License-Identifier: CC-BY-4.0
# Hardware verification adapted from Akerasoft/SNEStoUSB validate.ps1.
param([string]$KiCadCli = 'kicad-cli', [string]$ExpectedVersion = '10.0.8', [string]$FootprintDir = '')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$hw = Join-Path $root 'hardware/OpenSNESJoystick'
$out = Join-Path $root ('validation/' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Path $out -Force | Out-Null
$results = @()
$sch = Join-Path $hw 'OpenSNESJoystick.kicad_sch'
$pcb = Join-Path $hw 'OpenSNESJoystick.kicad_pcb'
function Check([string]$Name, [scriptblock]$Action) {
    try {
        & $Action
        $script:results += [pscustomobject]@{Check=$Name; Status='PASS'; Detail='Check completed'}
    } catch {
        $script:results += [pscustomobject]@{Check=$Name; Status='FAIL'; Detail=$_.Exception.Message}
    }
}
function Native([string]$LogName, [string[]]$ArgsList) {
    $log = Join-Path $out ($LogName + '.log')
    Add-Content (Join-Path $out 'commands.txt') ($KiCadCli + ' ' + ($ArgsList -join ' '))
    & $KiCadCli @ArgsList 2>&1 | Out-File -FilePath $log -Encoding utf8
    $code = $LASTEXITCODE
    Add-Content (Join-Path $out 'commands.txt') ('Exit code: ' + $code)
    if ($code -ne 0) { throw "$KiCadCli exit code $code; see $log" }
}
function SaveHashes([string[]]$Paths, [string]$Destination, [string]$Prefix) {
    @($Paths | Sort-Object | ForEach-Object {
        [pscustomobject]@{Path=$_.Substring($Prefix.Length).TrimStart([char[]]@('\','/')).Replace('\','/'); SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $_).Hash.ToLowerInvariant()}
    }) | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 -LiteralPath $Destination
}
$inputs = @(Get-ChildItem -LiteralPath $hw -Recurse -File | Where-Object {
    $_.Name -match '\.kicad_(sch|pcb|pro|sym|mod|dru)$' -or $_.Name -in @('sym-lib-table','fp-lib-table','pin-net-audit.csv')
} | ForEach-Object FullName)
$inputs += (Join-Path $root 'requirements.md')
$inputs += $PSCommandPath
$before = @{}
foreach ($p in $inputs) { $before[$p] = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }
SaveHashes $inputs (Join-Path $out 'input-hashes.json') $root
Push-Location $hw
try {
    Check 'KiCad version' {
        Native 'version' @('version')
        $v = Get-Content (Join-Path $out 'version.log') -Raw
        if ($v -notmatch ('(?<![\d.])' + [regex]::Escape($ExpectedVersion) + '(?![\d.])')) { throw "Expected KiCad $ExpectedVersion; see version.log" }
    }
    Check 'Capture installed footprint library definitions' {
        $candidates = @()
        if ($FootprintDir) {
            $candidates += $FootprintDir
        } else {
            if ($env:KICAD10_FOOTPRINT_DIR) { $candidates += $env:KICAD10_FOOTPRINT_DIR }
            $exe = (Get-Command -Name $KiCadCli -CommandType Application | Select-Object -First 1).Source
            $install = Split-Path -Parent (Split-Path -Parent $exe)
            $candidates += (Join-Path $install 'share/kicad/footprints')
            if ($env:ProgramFiles) {
                $candidates += (Join-Path $env:ProgramFiles 'KiCad/10.0/share/kicad/footprints')
            }
        }
        $relative = @(
            'Package_DIP.pretty/DIP-16_W7.62mm.kicad_mod',
            'Connector_JST.pretty/JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical.kicad_mod',
            'Connector_JST.pretty/JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical.kicad_mod',
            'Resistor_THT.pretty/R_Axial_DIN0207_L6.3mm_D2.5mm_P10.16mm_Horizontal.kicad_mod',
            'Capacitor_THT.pretty/C_Disc_D5.0mm_W2.5mm_P5.00mm.kicad_mod'
        )
        $library = $null
        foreach ($candidate in $candidates) {
            if (!$candidate) { continue }
            $missing = @($relative | Where-Object { !(Test-Path -LiteralPath (Join-Path $candidate $_) -PathType Leaf) })
            if ($missing.Count -eq 0) { $library = $candidate; break }
        }
        if (!$library) { throw 'Cannot locate all five installed footprints. Specify -FootprintDir with the KiCad footprints directory.' }
        $capture = Join-Path $out 'installed-footprints'
        New-Item -ItemType Directory -Force -Path $capture | Out-Null
        foreach ($item in $relative) {
            $destination = Join-Path $capture $item
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
            Copy-Item -LiteralPath (Join-Path $library $item) -Destination $destination
        }
        SaveHashes @(Get-ChildItem -LiteralPath $capture -Recurse -File | ForEach-Object FullName) (Join-Path $out 'installed-footprint-hashes.json') $capture
    }
    Check 'Schematic ERC' {
        Native 'erc' @('sch','erc','--severity-all','--severity-exclusions','--exit-code-violations','-o',(Join-Path $out 'erc.rpt'),$sch)
        if (!(Test-Path (Join-Path $out 'erc.rpt'))) { throw 'ERC report missing' }
    }
    Check 'PCB DRC and schematic parity' {
        Native 'drc' @('pcb','drc','--schematic-parity','--refill-zones','--severity-all','--severity-exclusions','--exit-code-violations','-o',(Join-Path $out 'drc.rpt'),$pcb)
        if (!(Test-Path (Join-Path $out 'drc.rpt'))) { throw 'DRC report missing' }
    }
    Check 'Native schematic netlist export' {
        Native 'netlist' @('sch','export','netlist','--format','kicadxml','-o',(Join-Path $out 'netlist.xml'),$sch)
        if (!(Test-Path (Join-Path $out 'netlist.xml'))) { throw 'Netlist missing' }
    }
    Check 'Native netlist versus pin audit' {
        [xml]$xml = Get-Content -LiteralPath (Join-Path $out 'netlist.xml') -Raw
        $expected = @{}
        foreach ($row in (Import-Csv (Join-Path $hw 'pin-net-audit.csv'))) {
            $key = "$($row.Reference):$($row.Pin)"
            if ($expected.ContainsKey($key)) { throw "Duplicate expected pin $key" }
            $expected[$key] = $row.Net
        }
        $actual = @{}
        $sizes = @{}
        foreach ($net in $xml.SelectNodes('/export/nets/net')) {
            $nodes = @($net.SelectNodes('node'))
            foreach ($node in $nodes) {
                $key = "$($node.GetAttribute('ref')):$($node.GetAttribute('pin'))"
                if ($actual.ContainsKey($key)) { throw "Duplicate native pin $key" }
                $actual[$key] = $net.GetAttribute('name').TrimStart('/')
                $sizes[$key] = $nodes.Count
            }
        }
        $comparison = @(foreach ($key in ($expected.Keys | Sort-Object)) {
            $want = $expected[$key]
            $got = if ($actual.ContainsKey($key)) { $actual[$key] } else { 'ABSENT' }
            $ok = if ($want -eq 'NC') {
                $got -eq 'ABSENT' -or ($got -like 'unconnected-*' -and $sizes[$key] -eq 1)
            } else { $got -ceq $want }
            [pscustomobject]@{Pin=$key; Expected=$want; Actual=$got; Status=$(if ($ok) {'PASS'} else {'FAIL'})}
        })
        $comparison | Export-Csv -NoTypeInformation (Join-Path $out 'netlist-comparison.csv')
        $unexpected = @($actual.Keys | Where-Object { !$expected.ContainsKey($_) })
        if ($unexpected.Count -gt 0) { throw "Unexpected native netlist pins: $($unexpected -join ', ')" }
        if ($comparison.Status -contains 'FAIL') { throw 'Native schematic netlist does not match pin audit' }
    }
} finally { Pop-Location }
Check 'Input source unchanged' {
    foreach ($p in $inputs) {
        if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ne $before[$p]) { throw "Input modified: $p" }
    }
}
$results += [pscustomobject]@{Check='Manual release gates'; Status='PENDING'; Detail='Review rule severities/exclusions, all reports, FreeCAD fit, physical harness, SNES supply/load budget, bench protocol, and CAM/manufacturing evidence; see verification.md'}
$results | Export-Csv -NoTypeInformation (Join-Path $out 'summary.csv')
$results | Format-Table -AutoSize
SaveHashes @(Get-ChildItem -LiteralPath $out -Recurse -File | ForEach-Object FullName) (Join-Path $out 'output-hashes.json') $out
Write-Host "REVIEW ONLY / NOT FOR FABRICATION. Reports: $out"
if ($results.Status -contains 'FAIL') { exit 1 }
# Exit 0 means automated checks passed only; manual release gates remain pending.
exit 0
