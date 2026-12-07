# Changelog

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
