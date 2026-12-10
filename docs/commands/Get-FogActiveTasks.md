---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogActiveTasks
schema: 2.0.0
---

# Get-FogActiveTasks

## SYNOPSIS
Gets the current active tasks

## SYNTAX

```
Get-FogActiveTasks [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Gets the current active tasks and expands them into an object

## EXAMPLES

### EXAMPLE 1
```
Get-FogActiveTasks
```

This will list any active tasks and their properties

Expected output:
\[ { "id": 1, "name": "ExampleTask" } \]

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

## RELATED LINKS
