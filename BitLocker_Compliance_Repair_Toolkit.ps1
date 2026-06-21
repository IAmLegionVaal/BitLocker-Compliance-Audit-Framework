[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
param(
 [ValidatePattern('^[A-Z]$')][string]$DriveLetter='C',
 [switch]$ResumeProtection,
 [switch]$AddRecoveryPasswordProtector,
 [switch]$BackupRecoveryProtectorToAD,
 [switch]$EnableAutoUnlock,
 [switch]$DryRun,
 [switch]$Yes,
 [string]$OutputPath=(Join-Path $env:ProgramData 'BitLockerComplianceRepair')
)
$ErrorActionPreference='Stop';$script:Failures=0;$script:Actions=0
$run=Join-Path $OutputPath (Get-Date -Format yyyyMMdd_HHmmss);New-Item -ItemType Directory $run -Force|Out-Null
$log=Join-Path $run 'repair.log';$before=Join-Path $run 'before.json';$after=Join-Path $run 'after.json'
function Log($m){"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"|Tee-Object -FilePath $log -Append}
function Admin{$p=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent());$p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)}
$mount="${DriveLetter}:"
function State{Get-BitLockerVolume -MountPoint $mount -ErrorAction Stop|Select-Object MountPoint,VolumeType,VolumeStatus,ProtectionStatus,EncryptionMethod,EncryptionPercentage,AutoUnlockEnabled,@{n='KeyProtectorTypes';e={$_.KeyProtector.KeyProtectorType -join ','}}}
function Act($d,[scriptblock]$a){$script:Actions++;Log $d;if($DryRun){Log "DRY-RUN: $d";return};try{&$a;Log "SUCCESS: $d"}catch{$script:Failures++;Log "FAILED: $d - $($_.Exception.Message)"}}
$volume=State;$volume|ConvertTo-Json -Depth 6|Set-Content $before -Encoding UTF8
if(-not($ResumeProtection -or $AddRecoveryPasswordProtector -or $BackupRecoveryProtectorToAD -or $EnableAutoUnlock)){Write-Error 'Choose at least one repair action.';exit 2}
if(-not $DryRun -and -not(Admin)){Write-Error 'Run from elevated PowerShell.';exit 4}
if(-not $Yes -and -not $DryRun){if((Read-Host "Apply selected BitLocker compliance changes to $mount? Confirm recovery access and type YES") -ne 'YES'){Log 'Cancelled.';exit 10}}
if($ResumeProtection -and $volume.ProtectionStatus -ne 'On'){Act "Resuming BitLocker protection on $mount" {Resume-BitLocker -MountPoint $mount}}
if($AddRecoveryPasswordProtector){Act "Adding recovery password protector to $mount" {Add-BitLockerKeyProtector -MountPoint $mount -RecoveryPasswordProtector|Out-Null}}
if($BackupRecoveryProtectorToAD){$v=Get-BitLockerVolume -MountPoint $mount;$protectors=@($v.KeyProtector|Where-Object KeyProtectorType -eq RecoveryPassword);if(-not $protectors){Write-Error 'No recovery password protector exists. Add one first.';exit 2};foreach($kp in $protectors){Act "Backing up recovery protector $($kp.KeyProtectorId) to Active Directory" {Backup-BitLockerKeyProtector -MountPoint $mount -KeyProtectorId $kp.KeyProtectorId}}}
if($EnableAutoUnlock){if($volume.VolumeType -eq 'OperatingSystem'){Write-Error 'Auto-unlock is not supported for the operating system volume.';exit 2};Act "Enabling auto-unlock on $mount" {Enable-BitLockerAutoUnlock -MountPoint $mount}}
Start-Sleep 2;State|ConvertTo-Json -Depth 6|Set-Content $after -Encoding UTF8
if($script:Failures){exit 20};Log "Repair completed. Actions: $script:Actions";exit 0
