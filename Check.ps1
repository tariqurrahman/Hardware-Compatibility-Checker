#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$PolicyPath = (Join-Path $PSScriptRoot 'requirements.json'),
    [switch]$Console,
    [switch]$Demo,
    [Parameter(DontShow)][switch]$TestLayout,
    [string]$CsvPath
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\Checks.ps1"
. "$PSScriptRoot\Inventory.ps1"
$policy = Read-Policy $PolicyPath

function Get-Report {
    $facts = if ($Demo) {
        @{
            Windows = @{ Edition='Professional'; Build=22631; Is64=$true; Type=1 }
            MemoryGiB=16GB; SystemVolumeGiB=256GB; Width=1920; Height=900
            Cpu='Intel Core i5-10400'; Word='Word.Application.16'; Elevated=$false
        }
    } else {
        if ($env:OS -ne 'Windows_NT') { throw 'Live checks require Windows.' }
        Get-DeviceFacts
    }
    Test-Compatibility -Facts $facts -Policy $policy
}

$rows = @(Get-Report)
if ($CsvPath) { $rows | Export-Csv -LiteralPath $CsvPath -NoTypeInformation -Encoding UTF8 -NoClobber }
if ($Console) { $rows; return }

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object System.Windows.Forms.Form
$form.Text = if ($Demo) { 'Compatibility checker | Demo' } else { 'Windows compatibility checker' }
$form.StartPosition = 'CenterScreen'
$form.ClientSize = [Drawing.Size]::new(1080,480)
$form.MinimumSize = [Drawing.Size]::new(720,400)
$form.Font = [Drawing.Font]::new('Segoe UI',10)
$form.BackColor = [Drawing.Color]::White

$summary = New-Object System.Windows.Forms.Label
$summary.SetBounds(20,20,850,35)
$summary.Anchor = 'Top,Left,Right'
$summary.Font = [Drawing.Font]::new('Segoe UI',13,[Drawing.FontStyle]::Bold)
$list = New-Object System.Windows.Forms.ListView
$list.SetBounds(20,70,1040,345)
$list.Anchor = 'Top,Bottom,Left,Right'
$list.View = 'Details'
$list.FullRowSelect = $true
$list.GridLines = $true
$list.HeaderStyle = 'Nonclickable'
foreach ($col in 'Check','Status','Observed','Requirement') {
    $width = switch ($col) { 'Check' {165} 'Status' {100} 'Observed' {360} default {390} }
    [void]$list.Columns.Add($col,$width)
}
$refresh = New-Object System.Windows.Forms.Button
$refresh.Text = 'Check again'
$refresh.SetBounds(900,14,160,40)
$refresh.Anchor = 'Top,Right'
$note = New-Object System.Windows.Forms.Label
$note.SetBounds(20,430,1040,40)
$note.Anchor = 'Bottom,Left,Right'
$note.Text = 'Unknown means manual review is needed. The admin token is excluded from totals.'
$form.Controls.AddRange(@($summary,$list,$refresh,$note))

function Show-Report($Results) {
    $list.Items.Clear()
    $counts = @{ Pass=0; Fail=0; Unknown=0 }
    foreach ($row in $Results) {
        $item = $list.Items.Add($row.Check)
        $item.SubItems.AddRange([string[]]@($row.Status,$row.Observed,$row.Requirement))
        if ($row.Check -eq 'Admin token') { continue }
        $counts[$row.Status]++
        $item.ForeColor = switch ($row.Status) {
            Pass { [Drawing.Color]::DarkGreen }
            Fail { [Drawing.Color]::Firebrick }
            Unknown { [Drawing.Color]::DarkGoldenrod }
        }
    }
    $summary.Text = "Device readiness   |   $($counts.Pass) passed    $($counts.Fail) failed    $($counts.Unknown) unknown"
}
$refresh.Add_Click({
    $form.UseWaitCursor = $true
    try { Show-Report (Get-Report) }
    catch { [void][Windows.Forms.MessageBox]::Show($_.Exception.Message) }
    finally { $form.UseWaitCursor = $false }
})
try {
    Show-Report $rows
    if ($TestLayout) {
        if ($list.Items.Count -ne 8 -or $list.Columns.Count -ne 4) { throw 'Incomplete report view' }
        if ($Demo -and $summary.Text -notlike '*5 passed*1 failed*1 unknown*') { throw 'Incorrect totals' }
    } else {
        [void]$form.ShowDialog()
    }
} finally { $form.Dispose() }
