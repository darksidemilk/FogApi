---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-WinBcdIdFromDescription
schema: 2.0.0
---

# Get-WinBcdIdFromDescription

## SYNOPSIS
Maps a firmware boot entry description to the bcd object guid bcdedit uses for it

## SYNTAX

```
Get-WinBcdIdFromDescription [-description] <String> [-bcdOutput <String[]>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
\`bcdedit /set {fwbootmgr} displayorder\` takes bcd object guids, while the firmware itself
names entries by number (Boot0003).
The one field both sides show is the description, which
bcdedit prints verbatim as the firmware stores it - measured on a real machine, trailing
space and all.

So once the network entry has been identified honestly, by its device path, this walks
\`bcdedit /enum firmware\` and hands back the guid of the block whose description matches.
That means the description is used only to correlate two views of an entry already
identified, never to work out what the entry is.

Returns null when no block matches.

## EXAMPLES

### EXAMPLE 1
```
Get-WinBcdIdFromDescription -description 'UEFI PXEv4 (MAC:525400123456)'
```

Returns the {guid} bcdedit knows that entry by

## PARAMETERS

### -description
The firmware's description for the entry, as read out of its Boot#### variable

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

### -bcdOutput
The lines of \`bcdedit /enum firmware\`.
Defaults to running it.
Present so the parsing can be
tested against captured output.

```yaml
Type: String[]
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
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
Private helper for Get-WinBcdPxeId.

## RELATED LINKS
