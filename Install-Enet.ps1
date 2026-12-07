#Requires -Version 5.1
[CmdletBinding()]
param([Parameter(Mandatory)][string]$SourceDirectory,[string]$LogDirectory="$env:ProgramData\EnetInstaller",[switch]$DisableSmartScreen)
$ErrorActionPreference='Stop'
$principal=New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if(!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'Run Enet-Installer.exe to request administrator access.'}
$null=New-Item -ItemType Directory -Path $LogDirectory -Force
$lock=New-Object Threading.Mutex($false,'Global\EnetInstaller')
if(!$lock.WaitOne(0)){throw 'Another Enet installation is running.'}
$report=[ordered]@{Version='1.1.0';Status='Installing';Stage='Preflight';Started=(Get-Date).ToString('o');RebootRequired=$false}
function Save-Report { $report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $LogDirectory 'status.json') -Encoding UTF8 }
function Stage($name){$report.Stage=$name;Save-Report}
function Assert-Media($name,$publisher){
 $file=Join-Path $SourceDirectory $name
 if(!(Test-Path -LiteralPath $file -PathType Leaf)){throw "Missing required file: $name"}
 $sig=Get-AuthenticodeSignature -LiteralPath $file
 if($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch $publisher){throw "Invalid installer signature/publisher: $name ($($sig.Status))"}
 return $file
}
function Run-Installer($file,$arguments){
 $p=Start-Process -FilePath $file -ArgumentList $arguments -Wait -PassThru
 if($p.ExitCode -notin @(0,1641,3010)){throw "Installer failed: $([IO.Path]::GetFileName($file)), exit $($p.ExitCode)"}
 if($p.ExitCode -in @(1641,3010)){$report.RebootRequired=$true}
 return $p.ExitCode
}
function Uninstall-Entries { @(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue) }
Start-Transcript -Path (Join-Path $LogDirectory 'install.log') -Append | Out-Null
try {
 Save-Report
 $crystal=Assert-Media 'CR13SP29MSI32_0-10010309.MSI' 'SAP'
 $pdf=Assert-Media 'PDFCreator-6_3_1-Setup.exe' 'pdfforge|Avanquest Software'
 $framework=Assert-Media 'NDP472-KB4054530-x86-x64-AllOS-ENU.exe' 'Microsoft Corporation'
 $font=Join-Path $SourceDirectory 'I_2_526.TTF'
 if(!(Test-Path -LiteralPath $font)){
  $zip=Join-Path $SourceDirectory 'I_2_526.zip'
  if(!(Test-Path -LiteralPath $zip)){throw 'Missing I_2_526.TTF or I_2_526.zip'}
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $archive=[IO.Compression.ZipFile]::OpenRead($zip)
  try {
   $entry=@($archive.Entries | Where-Object { $_.Name -ieq 'I_2_526.TTF' })
   if($entry.Count -ne 1 -or $entry[0].Length -gt 10MB){throw 'Font archive must contain one I_2_526.TTF'}
   $font=Join-Path $LogDirectory 'I_2_526.TTF'
   [IO.Compression.ZipFileExtensions]::ExtractToFile($entry[0],$font,$true)
  } finally {$archive.Dispose()}
 }
 if($DisableSmartScreen){
  Stage 'SmartScreen'
  $system='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer'
  $edge='HKLM:\SOFTWARE\Policies\Microsoft\Edge'
  $report.PreviousSmartScreen=(Get-ItemProperty $system -Name SmartScreenEnabled -ErrorAction SilentlyContinue).SmartScreenEnabled
  $report.PreviousEdgeSmartScreen=(Get-ItemProperty $edge -Name SmartScreenEnabled -ErrorAction SilentlyContinue).SmartScreenEnabled
  New-ItemProperty $system -Name SmartScreenEnabled -Value Off -PropertyType String -Force | Out-Null
  $null=New-Item $edge -Force
  New-ItemProperty $edge -Name SmartScreenEnabled -Value 0 -PropertyType DWord -Force | Out-Null
  $report.SmartScreen='Disabled for Explorer and Edge; managed policy may override these settings'
 }
 Stage '.NET Framework'
 $release=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue).Release
 if($release -lt 461808){$report.FrameworkExit=Run-Installer $framework '/q /norestart'}else{$report.FrameworkSkipped=$true}
 $report.FrameworkRelease=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction SilentlyContinue).Release
 if($report.FrameworkRelease -lt 461808 -and !$report.RebootRequired){throw '.NET Framework 4.7.2 or later was not detected after setup'}
 Stage 'Barcode font'
 Add-Type -AssemblyName System.Drawing
 $collection=New-Object Drawing.Text.PrivateFontCollection
 try {$collection.AddFontFile($font);$fontName=$collection.Families[0].Name}finally{$collection.Dispose()}
 $destination=Join-Path $env:WINDIR 'Fonts\I_2_526.TTF'
 if(!(Test-Path -LiteralPath $destination) -or (Get-FileHash $font).Hash -ne (Get-FileHash $destination).Hash){Copy-Item -LiteralPath $font -Destination $destination -Force}
 New-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name ($fontName+' (TrueType)') -Value 'I_2_526.TTF' -PropertyType String -Force | Out-Null
 Add-Type 'using System; using System.Runtime.InteropServices; public static class EnetFonts { [DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern int AddFontResource(string path); [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessageTimeout(IntPtr h,uint m,IntPtr w,IntPtr l,uint f,uint t,out IntPtr r); }'
 $null=[EnetFonts]::AddFontResource($destination);$result=[IntPtr]::Zero
 $null=[EnetFonts]::SendMessageTimeout([IntPtr]65535,0x1D,[IntPtr]::Zero,[IntPtr]::Zero,2,1000,[ref]$result)
 $report.Font=$fontName
 Stage 'Crystal Reports 32-bit'
 $installed=@(Uninstall-Entries | Where-Object { $_.DisplayName -match 'SAP Crystal Reports.*runtime.*32' -and [version]$_.DisplayVersion -ge [version]'13.0.29' })
 if(!$installed.Count){$report.CrystalExit=Run-Installer 'msiexec.exe' ('/i "'+$crystal+'" /qn /norestart /L*v "'+$LogDirectory+'\crystal.log"')}else{$report.CrystalSkipped=$true}
 $installed=@(Uninstall-Entries | Where-Object { $_.DisplayName -match 'SAP Crystal Reports.*runtime.*32' -and [version]$_.DisplayVersion -ge [version]'13.0.29' })
 if(!$installed.Count){throw 'Crystal Reports 32-bit runtime was not detected after setup'}
 $report.CrystalVersion=$installed[0].DisplayVersion
 Stage 'PDFCreator'
 $pdfPath=Join-Path $env:ProgramFiles 'PDFCreator\PDFCreator.exe'
 if(!(Test-Path -LiteralPath $pdfPath) -or [version](Get-Item $pdfPath).VersionInfo.FileVersion -lt [version]'6.3.1'){
  $report.PdfExit=Run-Installer $pdf ('/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- /COMPONENTS="none" /LogFile="'+$LogDirectory+'\pdfcreator.log"')
 }else{$report.PdfSkipped=$true}
 if(!(Test-Path -LiteralPath $pdfPath)){throw 'PDFCreator executable was not detected after setup'}
 $report.PdfVersion=(Get-Item $pdfPath).VersionInfo.FileVersion
 $report.PdfPrinters=@(Get-CimInstance Win32_Printer | Where-Object Name -like '*PDFCreator*' | Select-Object -ExpandProperty Name)
 if(!$report.PdfPrinters.Count){throw 'PDFCreator printer was not detected after setup'}
 $report.Status='Prerequisites installed';$report.Stage='Complete';Save-Report
} catch {$report.Status='Failed';$report.Error=$_.Exception.Message;Save-Report;Write-Error $_ -ErrorAction Continue;exit 1
} finally {Stop-Transcript | Out-Null;$lock.ReleaseMutex();$lock.Dispose()}
if($report.RebootRequired){exit 3010}
exit 0
