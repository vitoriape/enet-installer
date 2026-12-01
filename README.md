# enet-installer

![Platform](https://img.shields.io/badge/platform-Windows-0078D4) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1-5391FE) ![Version](https://img.shields.io/badge/version-1.0.0-475569)

<details>
<summary><strong>Index</strong></summary>

- [About](#about)
- [Install](#install)
- [Installer Files](#installer-files)
- [Results](#results)

</details>

## About

Standalone PowerShell installer for E.net prerequisites and its official ClickOnce
client. Supports ordinary Windows machines without a virtualization dependency.
Vendor installers are supplied separately; no proprietary binaries, accounts,
passwords or organization-specific settings are distributed in this repository.

## Install

<details>
<summary><strong>Installation steps</strong></summary>

Download the script, obtain the approved vendor installers, and place them in an
`installers` folder beside it. From Windows PowerShell 5.1:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-Enet.ps1
```

The prerequisite step requests administrator access. Read `status.json`; restart
Windows if required. Then open a normal, non-elevated PowerShell terminal under
the user who will use E.net and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Install-Enet.ps1 -ClientOnly
```

This opens the official E.net ClickOnce link. Confirm the vendor prompts and
complete the client installation. Opening the link is not proof of installation.

Custom locations:

```powershell
.\Install-Enet.ps1 -SourceDirectory 'D:\Installers\Enet' -LogDirectory 'C:\EnetLogs'
```

The script does not disable SmartScreen/Defender, change unrelated services, kill
other Windows Installer sessions or store login credentials.

</details>

## Installer Files

<details>
<summary><strong>Required vendor media</strong></summary>

| File | Purpose |
| --- | --- |
| `NDP472-KB4054530-x86-x64-AllOS-ENU.exe` | .NET Framework 4.7.2, only when an older release is present |
| `I_2_526.zip` | Barcode font archive containing `I_2_526.TTF` |
| `PDFCreator-6_3_1-Setup.exe` | PDFCreator, when not already installed |
| `CR13SP29MSI32_0-10010309.MSI` | SAP Crystal Reports 32-bit runtime, when not already installed |

Obtain compatible media from the vendors or your E.net supplier. Installation
validates Authenticode signatures and expected publisher names (Microsoft, SAP,
and pdfforge or Avanquest Software SAS for PDFCreator). Do not modify the
script to bypass signature failures; obtain a current approved signed installer.

Official E.net client: <https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application>

</details>

## Results

The default log directory is `%ProgramData%\EnetInstaller`, containing
`install.log`, `status.json` and vendor installation logs. Existing compatible
prerequisites are skipped. A failure stops the installation and records its stage.
Review pending reboot status before opening the client. Test with approved media
on a disposable Windows installation before deploying widely.
