---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Start-FogSnapin
schema: 2.0.0
---

# Start-FogSnapin

## SYNOPSIS
Starts a single snapin task for a given machine

## SYNTAX

### byId (Default)
```
Start-FogSnapin [-hostID <Object>] [-snapinId <String[]>] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byName
```
Start-FogSnapin [-hostID <Object>] [-snapinname <String[]>] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byName-byobj
```
Start-FogSnapin [-fogHost <Object>] [-snapinname <String[]>] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byId-byobj
```
Start-FogSnapin [-fogHost <Object>] [-snapinId <String[]>] [-TaskRequest <FogTaskRequest>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Requires the hostID of the fog host and then either the name of the snapin or the id of the snapin to deploy

## EXAMPLES

### EXAMPLE 1
```
Start-FogSnapin -hostID 42 -snapinname 'office365'
```

This will find the id of the snapin named 'office365' and deploy it on the host of id 42
The name of the host and the snapin will be output to the console before the task is started

Expected output:
""

### EXAMPLE 2
```
Start-FogSnapin -hostID 42 -snapinid 6
```

This will deploy a single snapin task for the snapin of id 6 for host 42
The name of the host and the snapin will be output to the console before the task is started

Expected output:
""

## PARAMETERS

### -hostID
The id of the host to deploy the task for

```yaml
Type: Object
Parameter Sets: byId, byName
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -fogHost
{{ Fill fogHost Description }}

```yaml
Type: Object
Parameter Sets: byName-byobj, byId-byobj
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -snapinname
The name of the snapin to deploy or list of names

```yaml
Type: String[]
Parameter Sets: byName, byName-byobj
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -snapinId
The id of the snapin to deploy

```yaml
Type: String[]
Parameter Sets: byId, byId-byobj
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -TaskRequest
A task request body, from New-FogTaskRequest or as a hashtable, used as the
base for the task this queues.
This cmdlet still sets deploySnapins itself;
anything else the request carries is sent as given.
An escape hatch for a
field this cmdlet does not expose.

```yaml
Type: FogTaskRequest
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

## RELATED LINKS
