# Changelog <img src="assets/project-icon.svg" width="48" height="48" align="right" alt="E.net Installer"/>

## Unreleased

- Keep essential README sections visible; collapse only longer workflow, troubleshooting and development references.

## [1.2.1] - 2026-12-09

- Include the root executable and matching SHA-256 checksum in Git for runnable fresh checkouts.
- Expand documentation with collapsible installation, detection, security, diagnostics, development and distribution guides.
- Add the documentation symbol and consistent project badges.


## [1.2.0] - 2026-12-07

- Portuguese/English setup wizard with welcome, options, progress and completion pages.
- Graphic sidebar, consistent spacing and Back/Next/Install/Finish navigation.
- Source and installation worker under src; build script under scripts.
- Executable and checksum generated directly in the project root.
- Cleaned generated build outputs from the project directory.


## [1.1.1] - 2026-12-07

- Corrects the ClickOnce activation URI passed to dfshim; URLs must not include literal quotation marks.


## [1.1.0] - 2026-12-07

- Single executable UI with administrator-only prerequisite worker and original-user ClickOnce launch.
- Complete Crystal Reports, barcode font, .NET and PDFCreator setup with post-install verification.
- Optional Explorer/Edge SmartScreen configuration and Windows Security shortcut.
- Visible completion/errors, reboot handling, source-folder selection and reproducible executable build.
- Removed the separate mock-only installer test script.


## [1.0.0] - 2026-12-01

- Standalone E.net prerequisite installer and per-user ClickOnce launch mode.
- Administrator elevation, prerequisite detection, publisher checks, logs and reboot reporting.
- Installer media and private runtime data excluded from Git.
