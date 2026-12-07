$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$null=New-Item -ItemType Directory artifacts -Force
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /win32manifest:src\app.manifest /platform:anycpu /optimize+ /out:artifacts\Enet-Installer.exe /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /reference:System.Web.Extensions.dll /resource:Install-Enet.ps1,Install-Enet.ps1 src\Launcher.cs
if($LASTEXITCODE -ne 0){throw 'Build failed'}
(Get-FileHash artifacts\Enet-Installer.exe -Algorithm SHA256).Hash.ToLower()+'  Enet-Installer.exe' | Set-Content artifacts\SHA256SUMS -Encoding ascii
