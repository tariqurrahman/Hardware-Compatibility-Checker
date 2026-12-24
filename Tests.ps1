$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Checks.ps1"
. "$PSScriptRoot\Inventory.ps1"
$p = Read-Policy "$PSScriptRoot\requirements.json"

function Assert-Status($Facts,$Check,$Expected) {
    $results = @(Test-Compatibility $Facts $p)
    $match = @($results | Where-Object Check -eq $Check)
    if ($results.Count -ne 8 -or $match.Count -ne 1 -or $match[0].Status -ne $Expected) {
        throw "$Check expected $Expected, got $($match.Status)"
    }
}

Assert-Status @{Width=1920;Height=900} 'Primary display' Fail
Assert-Status @{Width=1600;Height=1080} 'Primary display' Fail
Assert-Status @{Width=1920;Height=1080} 'Primary display' Pass
Assert-Status @{MemoryGiB=8GB} MemoryGiB Pass
Assert-Status @{MemoryGiB=(8GB-1)} MemoryGiB Fail
Assert-Status @{SystemVolumeGiB=200GB} SystemVolumeGiB Pass
Assert-Status @{SystemVolumeGiB=128GB} SystemVolumeGiB Fail
Assert-Status @{Cpu='Intel Core i5-10400'} Processor Pass
Assert-Status @{Cpu='Intel Core i7-6700K'} Processor Pass
Assert-Status @{Cpu='Intel Core i5-4200U'} Processor Fail
Assert-Status @{Cpu='AMD Ryzen 7'} Processor Unknown
Assert-Status @{Word='Word.Application.16'} 'Word registration' Pass
Assert-Status @{Word='Word.Application.15'} 'Word registration' Fail
Assert-Status @{Word='missing'} 'Word registration' Unknown
Assert-Status @{Elevated=$false} 'Admin token' Info
Assert-Status @{Elevated=$true} 'Admin token' Info
$os = @{Edition='Professional';Type=1;Build=22631;Is64=$true}
Assert-Status @{Windows=$os} Windows Pass
$homePolicy = Read-Policy "$PSScriptRoot\home.json"
$pc = @{Windows=@{Edition='Core';Type=1;Build=26300;Is64=$true}}
Assert-Status $pc Windows Fail
$win = Test-Compatibility $pc $homePolicy | Where-Object Check -eq Windows
if ($win.Status -ne 'Pass' -or $win.Observed -notlike 'Home (Core)*') { throw 'Home policy mismatch' }
$pc.Windows.Is64 = $false
if ((Test-Compatibility $pc $homePolicy | Where-Object Check -eq Windows).Status -ne 'Fail') { throw '32-bit accepted' }
$os.Type = 3
Assert-Status @{Windows=$os} Windows Fail
$single = @('Interface name : Wi-Fi','Number of supported bands : 1',' 2.4 GHz [example]')
$dual = @('Interface name : Wi-Fi','Number of supported bands : 2',' 2.4 GHz',' 5 GHz')
Assert-Status @{Bands=(Get-AdapterBands $dual)} 'Wi-Fi' Pass
Assert-Status @{Bands=(Get-AdapterBands $single)} 'Wi-Fi' Fail
Assert-Status @{Bands=(Get-AdapterBands @('Radio types supported : 802.11n'))} 'Wi-Fi' Unknown
Assert-Status @{Bands=(Get-AdapterBands ($single + $single))} 'Wi-Fi' Unknown
foreach ($r in (Test-Compatibility @{} $p)) {
    if ($r.Status -ne 'Unknown') { throw "Missing $($r.Check) should be Unknown" }
}
$demo = @(& "$PSScriptRoot\Check.ps1" -Demo -Console)
if ($demo.Count -ne 8 -or $demo[3].Status -ne 'Fail') { throw 'Demo failed' }
'Compatibility checks passed.'

if ($env:OS -eq 'Windows_NT') {
    & "$PSScriptRoot\Check.ps1" -Demo -TestLayout
    $csv = Join-Path $env:TEMP ("compatibility-" + [guid]::NewGuid() + ".csv")
    try {
        $rows = @(& "$PSScriptRoot\Check.ps1" -Demo -Console -CsvPath $csv)
        $saved = @(Import-Csv -LiteralPath $csv)
        if ($saved.Count -ne 8 -or $saved[3].Status -ne 'Fail') { throw 'CSV round trip failed' }
    } finally {
        if (Test-Path -LiteralPath $csv) { Remove-Item -LiteralPath $csv }
    }
    if ($env:GITHUB_ACTIONS -eq 'true') {
        $live = @(& "$PSScriptRoot\Check.ps1" -Console)
        if ($live.Count -ne 8) { throw 'Unexpected device report size' }
        foreach ($name in 'Windows','SystemVolumeGiB','Admin token') {
            $entry = $live | Where-Object Check -eq $name
            if (!$entry -or $entry.Status -eq 'Unknown') { throw "Missing runner evidence for $name" }
        }
    }
    'Windows smoke checks passed.'
}
