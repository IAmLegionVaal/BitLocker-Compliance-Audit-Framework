# BitLocker Compliance Audit Framework

PowerShell tools for BitLocker encryption and recovery-readiness auditing plus guarded compliance repair.

## Audit

Use the repository's audit framework to review encryption, protection and recovery-protector status.

## Repair

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\BitLocker_Compliance_Repair_Toolkit.ps1 -DriveLetter C -ResumeProtection -DryRun
```

Examples:

```powershell
.\BitLocker_Compliance_Repair_Toolkit.ps1 -DriveLetter C -ResumeProtection
.\BitLocker_Compliance_Repair_Toolkit.ps1 -DriveLetter C -AddRecoveryPasswordProtector
.\BitLocker_Compliance_Repair_Toolkit.ps1 -DriveLetter C -BackupRecoveryProtectorToAD
.\BitLocker_Compliance_Repair_Toolkit.ps1 -DriveLetter D -EnableAutoUnlock
```

The repair workflow captures volume protection and protector types before and after changes and supports `-DryRun`, confirmation, logs and clear exit codes. It does not display recovery passwords. Confirm recovery access before changing protectors or resuming protection.

## Author

Dewald Pretorius — L2 IT Support Engineer
