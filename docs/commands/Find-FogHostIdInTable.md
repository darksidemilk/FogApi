---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Find-FogHostIdInTable
schema: 2.0.0
---

# Find-FogHostIdInTable

## SYNOPSIS
Returns the host ids of the rows in a FOG table whose field equals a value.

## SYNTAX

```
Find-FogHostIdInTable [-class] <String> [-field] <String> [-value] <String>
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Used by Get-FogHost to find a host by mac or uuid when the host list does not carry
macs or inventory, which is the case on FOG 1.6.
It asks for the rows with FOG's
column filter as a trailing path segment (class/list/field=value), so the server
returns only the matching rows instead of the whole table.
If the server refuses that
path, it reads the whole table.
The rows are always matched here as well, so a server
that ignores the filter still gives the right answer.

## EXAMPLES

### EXAMPLE 1
```
Find-FogHostIdInTable -class macaddressassociation -field mac -value '00:11:22:33:44:55'
```

Returns the id of every host that has that mac address, as strings.

## PARAMETERS

### -class
The FOG class to read, such as macaddressassociation or inventory.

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

### -field
The column to match, such as mac or sysuuid.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -value
The value the column must equal.
Compared case-insensitively.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 3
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

## RELATED LINKS
