---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Set-WinEfiVariable
schema: 2.0.0
---

# Set-WinEfiVariable

## SYNOPSIS
Writes or deletes a uefi variable in the EFI global namespace

## SYNTAX

```
Set-WinEfiVariable [-name] <String> [[-value] <Byte[]>] [-namespaceGuid <String>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Writes raw bytes to a firmware variable through SetFirmwareEnvironmentVariableW.
Passing an empty byte array deletes the variable, which is how the win32 api
expresses removal, there is no separate delete call.

Returns true on success, false otherwise, and writes the win32 reason to the
verbose stream.

## EXAMPLES

### EXAMPLE 1
```
Set-WinEfiVariable -name BootNext -value ([BitConverter]::GetBytes([uint16]3))
```

Arms boot option 0003 for the next boot only

## PARAMETERS

### -name
The uefi variable name, for example BootNext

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

### -value
The bytes to store.
An empty array deletes the variable.

```yaml
Type: Byte[]
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: @()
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
Writing firmware variables needs SeSystemEnvironmentPrivilege
enabled, so an elevated or SYSTEM token; see Initialize-WinEfiApi.

## RELATED LINKS
