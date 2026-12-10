---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Initialize-WinEfiApi
schema: 2.0.0
---

# Initialize-WinEfiApi

## SYNOPSIS
Loads the Win32 firmware variable api and enables the privilege its calls require

## SYNTAX

```
Initialize-WinEfiApi [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Adds the \[FogApi.WinEfi\] p/invoke type for GetFirmwareEnvironmentVariableW and
SetFirmwareEnvironmentVariableW, then enables SeSystemEnvironmentPrivilege in the
current process token.

Holding a privilege and having it enabled are two different things.
A token carries
most privileges disabled, and both the read and the write fail with
ERROR_PRIVILEGE_NOT_HELD (1314) until AdjustTokenPrivileges switches this one on.
LocalSystem holds it disabled like everything else, so a service that skips this step
sees 1314 and looks exactly like a machine with no uefi.

Returns true when the api is usable, false on linux/macos.

## EXAMPLES

### EXAMPLE 1
```
Initialize-WinEfiApi
```

Loads the type and enables the privilege, returning true on windows

## PARAMETERS

### -ProgressAction
{{ Fill ProgressAction Description }}

```yaml
Type: ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES
Private helper for Get-WinEfiVariable and Set-WinEfiVariable.

## RELATED LINKS
