# Windows hardware compatibility checker

I co-developed this PowerShell tool for Winona State University Technical Support. It helps staff answer a common question from students and employees — does this personal computer meet the campus requirements?

The form brings hardware and software checks into one view so staff can explain which requirements a device meets and where it falls short.

## How the checks work

| Check | Windows data source |
| --- | --- |
| Installed memory | Total capacity across physical memory modules |
| Storage | Capacity of the first physical drive |
| Windows edition and processor | WMI operating system and processor queries |
| Display resolution | Video controller data from CIM |
| Wi-Fi capabilities | Wireless driver information from `netsh` |
| Office version indicator | Registered Word application version |

[Review the PowerShell form and validation logic](hardwareCompatibility.psf)

## Interpreting the results

The original checks use an 8 GB memory threshold and a 200 GB disk threshold. These are historical project settings. Verify current campus requirements before reusing them. The disk check measures capacity, not free space.

![Windows compatibility checker interface](hardware%20compatibility%20checker.PNG)
