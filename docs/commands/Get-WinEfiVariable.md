---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-WinEfiVariable
schema: 2.0.0
---

# Get-WinEfiVariable

## SYNOPSIS
Reads a uefi variable from the EFI global namespace and returns its raw bytes

## SYNTAX

```
Get-WinEfiVariable [-name] <String> [-namespaceGuid <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Reads a variable such as BootOrder, BootNext or Boot0003 out of firmware through
GetFirmwareEnvironmentVariableW and returns a byte array, or null when the variable
does not exist or firmware cannot be reached.

Unlike linux's efivarfs there is no 4 byte attribute word on the windows api, so the
bytes returned here are the value itself.

## EXAMPLES

### EXAMPLE 1
```
Get-WinEfiVariable BootOrder
```

Returns the raw bytes of the firmware boot order, a little endian uint16 per entry

## PARAMETERS

### -name
The uefi variable name, for example BootOrder, BootNext or Boot0003

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -namespaceGuid
The variable namespace guid in braces.
Defaults to the EFI global namespace
{8be4df61-93ca-11d2-aa0d-00e098032b8c}

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: {8be4df61-93ca-11d2-aa0d-00e098032b8c}
Accept pipeline input: False
Accept wildcard characters: False
```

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
Private helper.
Needs an elevated or SYSTEM token; see Initialize-WinEfiApi.

## RELATED LINKS
