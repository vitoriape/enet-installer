$ErrorActionPreference='Stop'
$projectRoot=Split-Path $PSScriptRoot -Parent
Push-Location $projectRoot
try {
 & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /win32manifest:src\app.manifest /platform:anycpu /optimize+ /out:Enet-Installer.exe /reference:System.Windows.Forms.dll /reference:System.Drawing.dll /reference:System.Web.Extensions.dll /resource:src\Install-Enet.ps1,Install-Enet.ps1 src\Launcher.cs
 if($LASTEXITCODE -ne 0){throw 'Build failed'}
 (Get-FileHash Enet-Installer.exe -Algorithm SHA256).Hash.ToLower()+'  Enet-Installer.exe' | Set-Content Enet-Installer.exe.sha256 -Encoding ascii
} finally {Pop-Location}
