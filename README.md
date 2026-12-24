# Windows Hardware Compatibility Checker

Back in 2021, I helped build [the original checker](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/tree/original-2021) at Winona State University so our support team could quickly see if a laptop met campus requirements.

Five years later, I came back to it. With [v2.0](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/releases/tag/v2.0.0), you can change the [requirements](requirements.json) without editing the script.

## Try it out

[Download the ZIP](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/archive/refs/heads/main.zip), unzip it and open PowerShell in that folder. Run `.\Check.ps1`.

If you’re on Windows Home like me, run `.\Check.ps1 -PolicyPath .\home.json` instead.
