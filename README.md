# Enet Installer

![Windows](https://img.shields.io/badge/platform-Windows-0078D4) ![Version](https://img.shields.io/badge/version-1.2.0-475569)

<details>
<summary><strong>Index</strong></summary>

- [About](#about)
- [Install](#install)
- [Installation Files](#installation-files)
- [Windows Protection](#windows-protection)
- [Logs](#logs)
- [Build](#build)
- [Project Structure](#project-structure)

</details>

## About

A Portuguese/English setup wizard installs the Enet prerequisites, then opens the official Enet ClickOnce application in the original user's session. Only prerequisite setup requests administrator privileges. Vendor media is supplied separately and is not redistributed in this public repository.

## Install

1. Download `Enet-Installer.exe` from [Releases](https://github.com/vitoriape/enet-installer/releases/latest).
2. Put the vendor files in an `installers` folder beside the executable, or select their folder with **Browse**.
3. Choose the setup language, click **Next**, select the installation folder and click **Install** and approve Windows' administrator prompt.
4. Complete the Enet ClickOnce confirmation. If a prerequisite requires a restart, restart Windows and run the installer again.

Existing compatible prerequisites are detected and verified. Failures stop installation and show the report location. A successful launch request does not confirm the ClickOnce installation or an Enet login.

## Installation Files

<details>
<summary><strong>Required vendor files</strong></summary>

| File | Component |
| --- | --- |
| `CR13SP29MSI32_0-10010309.MSI` | SAP Crystal Reports 13 SP29, 32-bit runtime |
| `I_2_526.zip` or `I_2_526.TTF` | Barcode font, registered system-wide |
| `NDP472-KB4054530-x86-x64-AllOS-ENU.exe` | .NET Framework 4.7.2; skipped on newer compatible versions |
| `PDFCreator-6_3_1-Setup.exe` | PDFCreator and PDF printer |

Microsoft, SAP and PDFCreator installer signatures and publishers are checked before changing the system. The font archive is read directly without extracting arbitrary archive paths. Obtain approved files from your Enet supplier.

The client opens from the [official Enet deployment](https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application); no local copy of the manifest is required.

</details>

## Windows Protection

**Disable Explorer and Edge SmartScreen** is optional and off by default. It reduces reputation/download protection machine-wide, persists after installation, and can be overridden by organizational policy. Previous values are recorded in `status.json`. Antivirus and firewall settings are unchanged.

Smart App Control is a different feature. The link in the installer opens Windows Security; if it blocks an approved application, review its setting there. The installer does not use undocumented registry changes to force Smart App Control off. Depending on the Windows version, turning it off can require a reset or reinstall to enable it again. See [Microsoft's Smart App Control documentation](https://support.microsoft.com/en-gb/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions).

The executable is currently unsigned. Verify the release SHA-256 checksum; Windows may display an unknown-publisher prompt. A signed vendor prerequisite does not sign this installer.

## Logs

`%ProgramData%\EnetInstaller` contains `install.log`, `status.json`, `crystal.log` and `pdfcreator.log`. The report records detected versions, the registered font, PDF printer, failure stage and restart requirements. The installer never restarts Windows automatically.

## Build

From Windows PowerShell 5.1:

```powershell
.\scripts\Build.ps1
```

Uses the C# compiler supplied with .NET Framework and creates `Enet-Installer.exe` and `Enet-Installer.exe.sha256` directly in the project root. No separate test installer is produced. Vendor binaries, local test results and credentials are excluded from Git.

## Project Structure

```text
enet-installer/
├── Enet-Installer.exe           # Generated executable; also available in Releases
├── Enet-Installer.exe.sha256    # Generated download checksum, not a credential
├── src/                        # Wizard, embedded installation worker and manifest
├── scripts/Build.ps1            # Rebuild the executable
├── installers/                 # Local vendor media, excluded from Git
├── README.md
└── CHANGELOG.md
```

Source files are versioned in Git; compiled executables and checksums are distributed through Releases. The executable includes its PowerShell worker, so users do not run a separate script.
