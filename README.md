# Enet Installer <img src="https://raw.githubusercontent.com/vitoriape/enet-installer/main/assets/enet-symbol.svg" width="48" height="48" align="right" alt="Enet Installer"/>

![Project](https://img.shields.io/badge/project-enet--installer-164780?style=flat-square) ![Windows](https://img.shields.io/badge/platform-Windows-475569?style=flat-square) ![Version](https://img.shields.io/badge/version-1.2.1-164780?style=flat-square) ![Runtime](https://img.shields.io/badge/runtime-.NET_Framework-475569?style=flat-square)

<details>
<summary><strong>Index</strong></summary>

- [About](#about)
- [Quick Start](#quick-start)
- [Requirements](#requirements)
- [Installation Files](#installation-files)
- [Setup Workflow](#setup-workflow)
- [Component Detection](#component-detection)
- [Windows Protection](#windows-protection)
- [Logs and Results](#logs-and-results)
- [Troubleshooting](#troubleshooting)
- [Build and Development](#build-and-development)
- [Project Structure](#project-structure)
- [Distribution](#distribution)
- [Official References](#official-references)

</details>

## About

Enet Installer prepares a Windows computer for the Enet client through a Portuguese/English setup wizard. It checks the supplied vendor media, installs missing prerequisites, registers the barcode font and opens the official ClickOnce deployment as the original user.

The prerequisite worker requests administrator access. The wizard stays in the user session so Enet is installed for the person who will use it. Vendor binaries, Enet accounts and organization-specific configuration are supplied separately.

## Quick Start

<details open>
<summary><strong>Run the executable</strong></summary>

1. Open **[Enet-Installer.exe](Enet-Installer.exe)** from the repository root, or download it from [Releases](https://github.com/vitoriape/enet-installer/releases/latest).
2. Place the approved vendor files in `installers/` beside it, or select their folder in the wizard.
3. Choose **Português (Brasil)** or **English**, then select **Avançar / Next**.
4. Select the media folder, review the optional protection setting and choose **Instalar / Install**.
5. Approve the Windows administrator prompt and wait for the finish page.
6. Complete the Enet ClickOnce confirmation if prompted. If a restart is required, restart Windows and run the installer again.

No separate PowerShell command, build step or test installer is required for normal use. GitHub's file page downloads the executable; launch the downloaded file from Windows.

</details>

## Requirements

<details>
<summary><strong>System, privileges and connectivity</strong></summary>

| Requirement | Purpose |
| --- | --- |
| Windows 10/11 desktop | Windows Forms wizard and ClickOnce support |
| Windows PowerShell 5.1 and .NET Framework 4.x | Embedded prerequisite worker and wizard runtime; supplied by supported Windows installations |
| Administrator approval | Machine-wide runtimes, barcode font, PDF printer and optional protection settings |
| Original user session | Per-user Enet ClickOnce activation |
| Approved installation media | Exact files listed below; these are not bundled into this repository |
| Internet access | Vendor certificate verification and Enet ClickOnce download/update |

Proxy, firewall and certificate policies must permit the vendor deployment. The installer does not configure Enet credentials or sign in to the application.

</details>

## Installation Files

<details>
<summary><strong>Required vendor media</strong></summary>

| File | Component | Handling |
| --- | --- | --- |
| `CR13SP29MSI32_0-10010309.MSI` | SAP Crystal Reports 13 SP29, **32-bit** | Installs the runtime if a compatible version is absent |
| `I_2_526.zip` or `I_2_526.TTF` | Interleaved 2 of 5 barcode font | Registers the font system-wide and notifies Windows |
| `NDP472-KB4054530-x86-x64-AllOS-ENU.exe` | .NET Framework 4.7.2 | Skips installation when a compatible newer Framework is detected |
| `PDFCreator-6_3_1-Setup.exe` | PDFCreator 6.3.1 and PDF printer | Verifies the executable and resulting printer |

Obtain these files from your Enet supplier or the relevant vendors. Names must match this table. If using the ZIP, it must contain one `I_2_526.TTF` file; arbitrary archive paths are not extracted.

Microsoft, SAP and PDFCreator installer signatures and expected publishers are checked before system changes. A renamed, damaged or unsigned installer is rejected. Do not bypass a signature error by substituting an unrelated installer.

`Enet.application` is opened from the official deployment URL. A local copy of that manifest is not required.

</details>

## Setup Workflow

<details>
<summary><strong>Wizard pages and execution order</strong></summary>

| Page | Action |
| --- | --- |
| Welcome | Select the wizard language |
| Installation options | Choose the media folder and optional SmartScreen setting |
| Progress | Approve elevation and follow the current worker stage |
| Finish | Review completion, restart requirements or the reported error |

The elevated worker performs these steps in order:

1. Validate media signatures and locate the barcode font.
2. Apply the optional Explorer/Edge SmartScreen setting when selected.
3. Detect or install .NET Framework.
4. Register the barcode font and notify applications of the change.
5. Detect or install the Crystal Reports 32-bit runtime.
6. Detect or install PDFCreator and verify its PDF printer.
7. Save the final report and restart requirement.

After successful prerequisite setup, the non-elevated wizard requests Enet activation through Windows ClickOnce. ClickOnce manages its own vendor download and confirmation dialogs. A launch request is distinct from a completed Enet installation or successful login.

The installer does not restart Windows automatically. Closing the wizard is prevented while the prerequisite worker is running.

</details>

## Component Detection

<details>
<summary><strong>Existing installations and repeat runs</strong></summary>

| Component | Detection |
| --- | --- |
| .NET Framework | Registry release value at least `461808`, the minimum supported 4.7.2 baseline |
| Crystal Reports | Registered 32-bit runtime version `13.0.29` or newer |
| Barcode font | Font file content and Windows font registration |
| PDFCreator | Installed executable version at least `6.3.1`, followed by PDF printer detection |

Compatible installed runtimes are reused. Existing installations are not removed or downgraded. Running setup again is the supported way to retry after resolving missing media or completing a required restart.

Installer exit codes `0`, `1641` and `3010` are recognized; restart codes are recorded. Other vendor exit codes stop the worker and are included in the failure report.

</details>

## Windows Protection

<details>
<summary><strong>SmartScreen, Smart App Control and executable signatures</strong></summary>

**Disable Explorer and Edge SmartScreen** is optional and off by default. Selecting it reduces download/reputation protection machine-wide and persists after installation. Previous values are recorded in `status.json`; organizational policy can override local settings. Antivirus and firewall settings are unchanged.

Smart App Control is a separate Windows feature. The wizard link opens Windows Security for manual configuration; the installer does not force it off through undocumented registry changes. Consult [Microsoft's Smart App Control documentation](https://support.microsoft.com/en-gb/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions) for the behavior of your Windows version.

The installer executable is currently unsigned. Windows can display an unknown-publisher prompt. The SHA-256 file checks download integrity; it is **not** a signing key, password or proof of publisher identity.

To verify a download in PowerShell:

```powershell
$expected = ((Get-Content .\Enet-Installer.exe.sha256 -Raw).Trim() -split '\s+')[0]
$actual = (Get-FileHash .\Enet-Installer.exe -Algorithm SHA256).Hash
if ($actual -ine $expected) { throw 'Executable checksum mismatch' }
```

</details>

## Logs and Results

<details>
<summary><strong>Report location and status fields</strong></summary>

Logs are written outside the repository to `%ProgramData%\EnetInstaller`.

| File | Contents |
| --- | --- |
| `install.log` | PowerShell transcript for prerequisite setup |
| `status.json` | Current stage, detected versions, result, restart requirement and failure details |
| `crystal.log` | Crystal Reports MSI log, when its installer runs |
| `pdfcreator.log` | PDFCreator setup log, when its installer runs |

Useful report fields include `Version`, `Status`, `Stage`, `RebootRequired`, `FrameworkRelease`, `CrystalVersion`, `Font`, `PdfVersion`, `PdfPrinters` and `Error`. Skipped compatible components have corresponding `*Skipped` flags.

Read the latest result:

```powershell
Get-Content "$env:ProgramData\EnetInstaller\status.json" -Raw | ConvertFrom-Json
```

A **Prerequisites installed** result covers the worker. ClickOnce and Enet have their own installation/runtime diagnostics. Vendor logs appear only when the corresponding vendor installer actually executes.

</details>

## Troubleshooting

<details>
<summary><strong>Common problems and next steps</strong></summary>

| Symptom | Check |
| --- | --- |
| Executable absent after obtaining sources | Download it from Releases or run `scripts/Build.ps1`; current Git checkouts include the root executable |
| Missing required file | Select the correct media folder and use the exact filenames listed above |
| Signature or publisher validation failed | Replace the file with approved vendor media; check Windows time, certificate trust and network access |
| Administrator prompt cancelled | Return to installation options and retry when administrator approval is available |
| Another installation is running | Wait for the existing Enet setup to finish |
| Crystal Reports installer failed | Read `crystal.log` and check its exit code; Enet requires the 32-bit runtime |
| PDFCreator printer not detected | Read the setup log and check Windows printing services and organizational printer policies |
| Restart required | Restart Windows, then run the wizard again |
| Enet download stalls | Check vendor connectivity, proxy/firewall rules and ClickOnce's diagnostic details; the download is managed by the vendor client |
| ClickOnce reports an invalid URI | Use the current executable; the deployment URI is passed without literal quotation marks |

Do not remove ClickOnce caches or unrelated applications as a generic repair step. Review the specific error first. If Enet fails after the prerequisites pass, include its ClickOnce details when contacting your Enet supplier.

</details>

## Build and Development

<details>
<summary><strong>Rebuild and update the executable</strong></summary>

Build on Windows with Windows PowerShell 5.1 and the .NET Framework C# compiler:

```powershell
git clone https://github.com/vitoriape/enet-installer.git
cd enet-installer
.\scripts\Build.ps1
```

The build embeds `src/Install-Enet.ps1` into `Enet-Installer.exe` and generates its SHA-256 checksum in the root. Users do not need the source worker to run the executable. No external NuGet packages or Node/Python environment are required.

When modifying the project:

1. Update the wizard or worker under `src/`.
2. Keep the wizard assembly, application manifest and worker report versions consistent.
3. Document the change in [CHANGELOG.md](CHANGELOG.md).
4. Rebuild and check wizard navigation and the embedded worker's PowerShell syntax.
5. Validate installation changes on a disposable Windows environment with approved media.
6. Commit source, root executable and matching checksum together, then attach those same binaries to the corresponding GitHub Release.

The build only compiles the executable; it does not run setup or change system configuration.

</details>

## Project Structure

<details>
<summary><strong>Files and responsibilities</strong></summary>

```text
enet-installer/
├── Enet-Installer.exe           # Runnable setup wizard, included in Git
├── Enet-Installer.exe.sha256    # Matching executable checksum
├── assets/
│   └── enet-symbol.svg          # Documentation symbol
├── src/
│   ├── Launcher.cs             # Wizard and elevated worker launcher
│   ├── Install-Enet.ps1         # Embedded prerequisite installation logic
│   └── app.manifest            # Original-user execution context
├── scripts/
│   └── Build.ps1               # Compile root executable and checksum
├── installers/                 # Optional local vendor media; excluded from Git
├── README.md
└── CHANGELOG.md
```

Vendor media, runtime logs, credentials and local build diagnostics are not part of the repository. Runtime reports belong under ProgramData. There is no separate test installer.

</details>

## Distribution

<details>
<summary><strong>Git checkout and release downloads</strong></summary>

The root executable and checksum are versioned alongside the source so a fresh checkout contains a runnable installer. Rebuilding replaces these files; include both in the same commit whenever the implementation changes.

[GitHub Releases](https://github.com/vitoriape/enet-installer/releases) provide the executable and checksum for users who do not need the source. Release tags identify the corresponding source version. Release downloads and repository binaries must match.

Only this project's executable is distributed. SAP, Microsoft, PDFCreator and Enet media remain vendor-supplied components subject to their own terms.

</details>

## Official References

<details>
<summary><strong>Vendor and platform documentation</strong></summary>

- [Ease Controller](https://www.easecontroller.com/) — vendor website.
- [Enet ClickOnce deployment](https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application) — client installation and activation.
- [PDFCreator setup parameters](https://docs.pdfforge.org/pdfcreator/en/pdfcreator/installing-pdfcreator/setup-command-line-parameters/) — vendor setup options.
- [Microsoft ClickOnce security](https://learn.microsoft.com/en-us/visualstudio/deployment/securing-clickonce-applications) — deployment security model.

</details>

---

[Releases](https://github.com/vitoriape/enet-installer/releases) · [Changelog](CHANGELOG.md) · [Source](https://github.com/vitoriape/enet-installer)
