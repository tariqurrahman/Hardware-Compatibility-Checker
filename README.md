# Windows Hardware Compatibility Checker

Back in 2021, I helped build [the original checker](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/tree/original-2021) at Winona State University. Our support team could check a laptop’s specs against campus requirements without digging through a bunch of Windows settings.

Five years later, I revisited it for [v2.0](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/releases/tag/v2.0.0). I moved the requirements into [a JSON file](requirements.json) so you can adjust things like the minimum RAM or storage without editing the PowerShell script.

I also fixed a display check that used to let a 1920 × 900 screen pass a 1920 × 1080 minimum. You can try that exact example in demo mode.

## Try it out

[Download this branch](https://github.com/tariqurrahman/Hardware-Compatibility-Checker/archive/refs/heads/modernization-v2.zip), unzip it and open PowerShell in that folder. No admin rights needed.

- Check your PC with `.\Check.ps1`.
- If you’re on Windows Home like me, use `.\Check.ps1 -PolicyPath .\home.json` instead.
- Try the sample PC with `.\Check.ps1 -Demo`.

If a result says **Unknown**, the checker couldn’t verify it. That’s your cue to take a closer look.
