function Test-Compatibility {
    param([Parameter(Mandatory)]$Facts, [Parameter(Mandatory)]$Policy)

    function Result($Name, $Value, $Target, $Meets) {
        $status = if ($null -eq $Meets) { 'Unknown' } elseif ($Meets) { 'Pass' } else { 'Fail' }
        [pscustomobject]@{
            Check = $Name
            Status = $status
            Observed = if ($null -eq $Value) { 'Unavailable' } else { "$Value" }
            Requirement = $Target
        }
    }

    $os = $Facts.Windows
    $target = "64-bit client, build $($Policy.MinimumBuild)+, " + ($Policy.Editions -join ', ')
    if ($os -and $os.Build -and $os.Edition -and $null -ne $os.Is64 -and $os.Type) {
        $ok = $os.Type -eq 1 -and $os.Is64 -and $os.Build -ge $Policy.MinimumBuild -and
            $Policy.Editions -contains $os.Edition
        $edition = if ($os.Edition -eq 'Core') { 'Home (Core)' } else { $os.Edition }
        $bits = if ($os.Is64) { '64-bit' } else { '32-bit' }
        if ($Policy.Editions -notcontains $os.Edition) {
            $target = 'Edition excluded. Allowed editions: ' + ($Policy.Editions -join ', ')
        }
        Result Windows "$edition, build $($os.Build), $bits" $target $ok
    } else { Result Windows $null $target $null }

    foreach ($key in 'MemoryGiB','SystemVolumeGiB') {
        $bytes = $Facts.$key
        $target = "At least $($Policy.$key) GiB"
        if ($bytes -gt 0) {
            Result $key ('{0:N2} GiB' -f ($bytes / 1GB)) $target ($bytes -ge ($Policy.$key * 1GB))
        } else { Result $key $null $target $null }
    }

    $target = "$($Policy.Width) x $($Policy.Height) minimum"
    if ($Facts.Width -gt 0 -and $Facts.Height -gt 0) {
        Result 'Primary display' "$($Facts.Width) x $($Facts.Height)" $target (
            $Facts.Width -ge $Policy.Width -and $Facts.Height -ge $Policy.Height)
    } else { Result 'Primary display' $null $target $null }

    $approved = $null
    if ($Facts.Cpu) {
        foreach ($pattern in $Policy.ApprovedCpuPatterns) {
            if ($Facts.Cpu -match $pattern) { $approved = $true; break }
        }
        if (!$approved -and $Facts.Cpu -match '\bi[3579]-[1-5]\d{3}[A-Z]*\b') { $approved = $false }
    }
    Result Processor $Facts.Cpu 'Approved CPU model (review unlisted models)' $approved

    $dual = $null
    $bands = $Facts.Bands
    if ($bands) { $dual = $bands -contains '2.4' -and $bands -contains '5' }
    $observed = if ($bands) { ($bands -join ' / ') + ' GHz' }
    Result 'Wi-Fi' $observed '2.4 and 5 GHz on one adapter' $dual

    $word = $null
    if ($Facts.Word -match '^Word\.Application\.(\d+)$') {
        $word = [int]$Matches[1] -ge $Policy.WordMajor
    }
    Result 'Word registration' $Facts.Word "Word major version $($Policy.WordMajor)+" $word

    $token = if ($Facts.Elevated) { 'Elevated' }
        elseif ($null -ne $Facts.Elevated) { 'Standard session' }
    $info = Result 'Admin token' $token 'No elevation required' $null
    if ($null -ne $token) { $info.Status = 'Info' }
    $info
}

function Read-Policy($Path) {
    $p = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    foreach ($k in 'MemoryGiB','SystemVolumeGiB','Width','Height','MinimumBuild','WordMajor') {
        if (($p.$k -isnot [int] -and $p.$k -isnot [long]) -or $p.$k -le 0) {
            throw "Expected a positive integer for $k"
        }
    }
    foreach ($k in 'Editions','ApprovedCpuPatterns') {
        if ($p.$k -isnot [array] -or !$p.$k.Count) { throw "Expected a nonempty array for $k" }
        foreach ($v in $p.$k) {
            if ($v -isnot [string] -or !$v.Trim()) { throw "Invalid entry in $k" }
            if ($k -eq 'ApprovedCpuPatterns') { $null = [regex]::new($v) }
        }
    }
    return $p
}
