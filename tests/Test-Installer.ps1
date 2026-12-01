$ErrorActionPreference='Stop'
$path=Join-Path $PSScriptRoot '../Install-Enet.ps1'
$tokens=$null;$issues=$null
$ast=[Management.Automation.Language.Parser]::ParseFile($path,[ref]$tokens,[ref]$issues)
if ($issues.Count) { throw ($issues | Out-String) }
$source=Get-Content -LiteralPath $path -Raw
if ($source -match 'Caucaia|Cecil|Atlantis|VBox|Stop-Process|Set-Service|Start-Service') { throw 'Unrelated project or system operation found.' }
foreach ($node in $ast.FindAll({param($n) $n -is [Management.Automation.Language.FunctionDefinitionAst]},$true)) {
    if ($node.Name -in @('Assert-Installer','Install-Process')) { Invoke-Expression $node.Extent.Text }
}
function Assert($condition,$message) { if (!$condition) { throw $message } }
$temporary=New-TemporaryFile
function Get-AuthenticodeSignature { param($LiteralPath) return $script:Signature }
function Start-Process { param($FilePath,$ArgumentList,[switch]$Wait,[switch]$PassThru) return [pscustomobject]@{ExitCode=$script:ExitCode} }
try {
    $script:Signature=[pscustomobject]@{Status='Valid';SignerCertificate=[pscustomobject]@{Subject='CN=Microsoft Corporation'}}
    Assert-Installer $temporary.FullName 'Microsoft Corporation'
    $rejected=$false;try {Assert-Installer $temporary.FullName 'SAP'} catch {$rejected=$true};Assert $rejected 'Wrong publisher accepted.'
    $script:Signature.SignerCertificate.Subject='CN=Avanquest Software SAS'
    Assert-Installer $temporary.FullName 'pdfforge|Avanquest Software SAS'
    $script:Signature.Status='NotSigned'
    $rejected=$false;try {Assert-Installer $temporary.FullName 'Microsoft'} catch {$rejected=$true};Assert $rejected 'Unsigned installer accepted.'
    foreach ($code in @(0,3010)) { $script:ExitCode=$code;Assert ((Install-Process 'mock.exe' '/test') -eq $code) 'Valid exit code rejected.' }
    $script:ExitCode=1603;$rejected=$false;try {Install-Process 'mock.exe' '/test'} catch {$rejected=$true};Assert $rejected 'Failed installer accepted.'
    Write-Output 'Installer parsing, publisher validation and process-result checks passed. No installation executed.'
} finally { Remove-Item -LiteralPath $temporary.FullName -Force }
