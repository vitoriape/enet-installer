#Requires -Version 5.1
# Install E.net prerequisites on Windows; launch the client in the owning user session.
[CmdletBinding()]
param(
    [switch]$ClientOnly,
    [string]$SourceDirectory,
    [string]$LogDirectory
)
$ErrorActionPreference='Stop'
if (!$SourceDirectory) { $SourceDirectory=Join-Path $PSScriptRoot 'installers' }
if (!$LogDirectory) { $LogDirectory=Join-Path $env:ProgramData 'EnetInstaller' }
$logRoot=$LogDirectory
if($ClientOnly) {
    Start-Process 'https://www.easecontroller.com/main/01_enet_ModControllerDK/00_System_sdll_File/Enet.application'
    exit
}
$identity=[Security.Principal.WindowsIdentity]::GetCurrent()
if(!(New-Object Security.Principal.WindowsPrincipal($identity)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $elevatedArgs='-NoProfile -ExecutionPolicy Bypass -File "'+$PSCommandPath+'" -SourceDirectory "'+$SourceDirectory+'" -LogDirectory "'+$LogDirectory+'"'
    $process=Start-Process powershell.exe -Verb RunAs -ArgumentList $elevatedArgs -Wait -PassThru
    exit $process.ExitCode
}
$null=New-Item -ItemType Directory -Path $logRoot -Force
$installationLock=New-Object Threading.Mutex($false,'Global\EnetInstaller')
if(!$installationLock.WaitOne(0)) {$installationLock.Dispose();throw 'An E.net installation is already running.'}
Start-Transcript -Path (Join-Path $logRoot 'install.log') -Append
$results=[ordered]@{Status='Installing';Stage='Framework';Started=(Get-Date).ToString('o')}
function Save-Report {$results | ConvertTo-Json -Depth 5 | Set-Content (Join-Path $logRoot 'status.json')}
function Assert-Installer([string]$File,[string]$Publisher) {
    if (!(Test-Path -LiteralPath $File -PathType Leaf)) { throw ('Installer missing: '+[IO.Path]::GetFileName($File)) }
    $signature=Get-AuthenticodeSignature -LiteralPath $File
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch $Publisher) { throw ('Installer publisher/signature validation failed: '+[IO.Path]::GetFileName($File)) }
}
function Install-Process($File,$Arguments) {
    $p=Start-Process -FilePath $File -ArgumentList $Arguments -Wait -PassThru
    if($p.ExitCode -notin @(0,3010)){throw "Installer failed: $File (exit $($p.ExitCode))"}
    return $p.ExitCode
}
try {
    Save-Report
    $source=$SourceDirectory
    $release=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue).Release
    if($release -lt 461808) {
        Assert-Installer (Join-Path $source 'NDP472-KB4054530-x86-x64-AllOS-ENU.exe') 'Microsoft Corporation'
        $results.FrameworkExit=Install-Process (Join-Path $source 'NDP472-KB4054530-x86-x64-AllOS-ENU.exe') '/q /norestart'
    }
    $results.FrameworkRelease=$release; Save-Report
    $results.Stage='Barcode font'; Save-Report
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory((Join-Path $source 'I_2_526.zip'),(Join-Path $logRoot ('font-'+[guid]::NewGuid().ToString('N'))))
    $font=Get-ChildItem $logRoot -Filter 'I_2_526.TTF' -Recurse | Select-Object -First 1
    $fontPath=Join-Path $env:WINDIR 'Fonts\I_2_526.TTF'
    if(!(Test-Path -LiteralPath $fontPath)) {Copy-Item -LiteralPath $font.FullName -Destination $fontPath}
    Add-Type -AssemblyName System.Drawing
    $fonts=New-Object Drawing.Text.PrivateFontCollection
    $fonts.AddFontFile($fontPath)
    $fontName=$fonts.Families[0].Name
    New-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name ($fontName+' (TrueType)') -Value 'I_2_526.TTF' -PropertyType String -Force | Out-Null
    $fonts.Dispose()
    $results.Font=$fontName
    $results.Stage='PDFCreator'; Save-Report
    $pdfInstalled=@(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object DisplayName -like 'PDFCreator*')
    if($pdfInstalled.Count -gt 0 -and (Test-Path "$env:ProgramFiles\PDFCreator\PDFCreator.exe")) {
        $results.PdfExit=0
        $results.PdfAlreadyInstalled=$true
    } else {
        Assert-Installer (Join-Path $source 'PDFCreator-6_3_1-Setup.exe') 'pdfforge|Avanquest Software SAS'
        $results.PdfExit=Install-Process (Join-Path $source 'PDFCreator-6_3_1-Setup.exe') ('/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /COMPONENTS="none" /LogFile="'+$logRoot+'\pdfcreator.log"')
    }
    Save-Report
    $results.Stage='Crystal Reports'; Save-Report
    $windowsInstaller=New-Object -ComObject WindowsInstaller.Installer
    if($windowsInstaller.ProductState('{29B54489-4060-4ADC-BEA6-23C72D864628}') -eq 5) {
        $results.CrystalExit=0
        $results.CrystalAlreadyInstalled=$true
    } else {
        Assert-Installer (Join-Path $source 'CR13SP29MSI32_0-10010309.MSI') 'SAP'
        $results.CrystalExit=Install-Process 'msiexec.exe' ('/i "'+(Join-Path $source 'CR13SP29MSI32_0-10010309.MSI')+'" /qn /norestart /L*v "'+$logRoot+'\crystal.log"')
    }
    Save-Report
    $results.RebootRequired=(@($results.FrameworkExit,$results.PdfExit,$results.CrystalExit) -contains 3010)
    $results.Status=if ($results.RebootRequired) {'Restart Windows before installing the client'} else {'Prerequisites installed; run with -ClientOnly in the owning user session'}
    Save-Report
} catch {
    $results.Status='Failed';$results.Error=$_.Exception.Message;Save-Report;throw
} finally {Stop-Transcript; $installationLock.ReleaseMutex(); $installationLock.Dispose()}


if ($results.RebootRequired) { exit 3010 }
