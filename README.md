# Windows Hardware Compatibility Checker

Back in 2021, I helped build this for the tech support team at Winona State University. The question we wanted to answer was pretty simple. Could a student or employee use their own laptop on campus? We put the checks in one window so the team could see what needed attention.

[See the original code and screenshot from February 23, 2021](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/tree/original-2021)

Five years later, I revisited the project. One change in [v2.0.0](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/releases/tag/v2.0.0) is that you can now change the requirements without touching the PowerShell code.

## Try it out

[Download the ZIP](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/archive/refs/heads/main.zip), extract it and open PowerShell in that folder. Windows PowerShell 5.1 or PowerShell 7 works. No extra modules or admin rights needed.

| What you want to do | Run |
| --- | --- |
| Try a sample PC | `.\Check.ps1 -Demo` |
| Check your PC | `.\Check.ps1` |
| Include Windows Home | `.\Check.ps1 -PolicyPath .\home.json` |
| See results in PowerShell | `.\Check.ps1 -Console` |
| Save a report | `.\Check.ps1 -Console -CsvPath .\results.csv` |

One thing I ran into on my own PC was Windows Home showing up as `Core`. The default settings only allow Pro, Education and Enterprise, so I added [home.json](home.json). You can also copy [requirements.json](requirements.json) and pass your own file with `-PolicyPath`. These are example settings, not current university requirements.

The checker reads your Windows edition, RAM, system drive capacity, display resolution, CPU, Wi-Fi bands and Word registration. It leaves your settings alone. **Unknown** means something needs a closer look, especially with unlisted CPUs or missing Wi-Fi details. The admin row is informational.

To run the tests, use `.\Tests.ps1`.
