function Get-AdapterBands([string[]]$Lines) {
    # Require a complete band listing for one adapter. Radio standards alone are ambiguous.
    $expected = 0
    $seen = @()
    $single = $null
    foreach ($line in $Lines) {
        if ($line -match '^\s*Number of supported bands\s*:\s*(\d+)\s*$') {
            $expected = [int]$Matches[1]
            $seen = @()
        } elseif ($expected -gt 0 -and $line -match '^\s*(2\.4|5|6)\s*GHz\b') {
            $seen += $Matches[1]
            if ($seen.Count -eq $expected) {
                if ($seen -contains '2.4' -and $seen -contains '5') { return $seen }
                $single = $seen
                $expected = 0
            }
        }
    }
    if ($Lines -and @($Lines -match '^\s*Interface name\s*:').Count -eq 1) { return $single }
}

function Get-DeviceFacts {
    $ErrorActionPreference = 'Stop'
    $data = @{}
    $queries = [ordered]@{
        Windows = {
            $os = Get-CimInstance Win32_OperatingSystem
            $key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
            @{
                Edition = Get-ItemPropertyValue -LiteralPath $key -Name EditionID
                Build = [int]$os.BuildNumber
                Is64 = [Environment]::Is64BitOperatingSystem
                Type = $os.ProductType
            }
        }
        MemoryGiB = {
            $modules = Get-CimInstance Win32_PhysicalMemory
            if ($modules -and !($modules | Where-Object { !$_.Capacity })) {
                ($modules | Measure-Object Capacity -Sum).Sum
            }
        }
        SystemVolumeGiB = {
            (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'").Size
        }
        Cpu = {
            (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
        }
        Bands = {
            # A host without wireless support can return a nonzero exit code.
            # Keep that result local to this probe so callers retain their exit status.
            $process = [Diagnostics.Process]::new()
            try {
                $process.StartInfo.FileName = "$env:SystemRoot\System32\netsh.exe"
                $process.StartInfo.Arguments = 'wlan show drivers'
                $process.StartInfo.UseShellExecute = $false
                $process.StartInfo.CreateNoWindow = $true
                $process.StartInfo.RedirectStandardOutput = $true
                [void]$process.Start()
                $output = $process.StandardOutput.ReadToEndAsync()
                if (!$process.WaitForExit(10000)) {
                    $process.Kill()
                    throw 'Wireless driver query timed out'
                }
                if ($process.ExitCode -eq 0) { Get-AdapterBands ($output.Result -split '\r?\n') }
            } finally { $process.Dispose() }
        }
        Word = {
            $key = 'Registry::HKEY_CLASSES_ROOT\Word.Application\CurVer'
            (Get-Item -LiteralPath $key).GetValue('')
        }
        Elevated = {
            $id = [Security.Principal.WindowsIdentity]::GetCurrent()
            try {
                $principal = [Security.Principal.WindowsPrincipal]::new($id)
                $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
            } finally { $id.Dispose() }
        }
        Display = {
            Add-Type -AssemblyName System.Windows.Forms
            [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        }
    }
    foreach ($key in $queries.Keys) {
        try { $data[$key] = & ($queries[$key]) }
        catch { Write-Verbose "$key unavailable. $_" }
    }
    $data.Width = $data.Display.Width
    $data.Height = $data.Display.Height
    $data
}
