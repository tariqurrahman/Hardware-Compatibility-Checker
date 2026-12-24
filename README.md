# Windows hardware compatibility checker

A read-only PowerShell utility for comparing a Windows PC with a configurable support policy. The desktop view shows the observed value, requirement and result for each check. The console returns the same rows as PowerShell objects.

**Version 2.0.0** · [Tariqur N.](https://github.com/tariqurrahman) · Windows PowerShell 5.1 or PowerShell 7 on Windows. No external modules required.

## Try the sample first

Download [the current version](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/archive/refs/heads/main.zip), extract it and open PowerShell in the extracted folder. Review the scripts and use your normal script execution policy.

```powershell
.\Check.ps1 -Demo
```

The fictional PC has a 1920 x 900 display. Its width meets the minimum but its height fails. Wi-Fi is unknown because there is no band data. The admin token is informational and excluded from readiness totals.

## Check a Windows PC

```powershell
.\Check.ps1
.\Check.ps1 -Console | Format-Table -Wrap
.\Check.ps1 -Console -CsvPath .\results.csv
```

Run in a normal user session. The checker does not request elevation or change device settings. CSV export refuses to overwrite an existing file. The report includes OS and hardware details. Review it before sharing.

## Checking Windows Home

Windows reports Home as `Core`. The default policy excludes Home. To allow it while keeping all other checks, run this from the extracted folder.

```powershell
.\Check.ps1 -PolicyPath .\home.json
```

## Define a policy

Copy [requirements.json](requirements.json), edit the copy and run `.\Check.ps1 -PolicyPath .\my-policy.json`. The defaults illustrate the original project goals. They do not represent current university requirements or a Windows 11 upgrade assessment.

| Check | Evidence and limitations |
| --- | --- |
| Windows | 64-bit client, minimum build and allowed edition IDs. The example admits Windows 10 and 11 Pro, Education and Enterprise. |
| Memory | Sum of installed module capacities, compared before rounding. |
| Storage | Capacity of the Windows volume, excluding other partitions. Both storage and memory use GiB. |
| Display | Current primary display dimensions reported by Windows Forms. Scaling or a remote session may affect the reading. |
| Processor | Configurable model patterns. The example recognizes selected Intel Core i5/i7/i9 model numbers and rejects matched older models. Review unlisted models, including AMD and Core Ultra, manually. This is not a benchmark. |
| Wi-Fi | Looks for explicit 2.4 and 5 GHz bands on one adapter in English driver output. Missing, localized or ambiguous output can produce Unknown. |
| Word | Word registration major version only. It cannot confirm Office licensing or distinguish subscription editions. |
| Admin token | Checks the current process token. Both standard and elevated sessions show Info. Neither affects the totals. |

**Unknown** means the check needs review. Use `-Verbose` to troubleshoot collection exceptions.

## Development

[Inventory.ps1](Inventory.ps1) collects device facts. [Checks.ps1](Checks.ps1) evaluates policy independently of the PC. [Check.ps1](Check.ps1) provides the UI and export. Run `.\Tests.ps1` for synthetic regression cases. On physical hardware, compare the readings with Windows Settings, try Check again after a display change and verify CSV output.

## Project history

I co-developed the original checker in February 2021 for Winona State University Technical Support to assess student and employee computers. The original PowerShell form is preserved in the 2021 commit history. The screenshot below shows that earlier interface. The modern version runs independently of the original form designer.

<details>
<summary>2021 interface</summary>

![Original Windows compatibility checker](hardware%20compatibility%20checker.PNG)

</details>
