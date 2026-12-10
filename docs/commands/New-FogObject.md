---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/New-FogObject
schema: 2.0.0
---

# New-FogObject

## SYNOPSIS
Create a new fog object with the api

## SYNTAX

```
New-FogObject [[-type] <String>] [[-jsonData] <Object>] [[-IDofObject] <String>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
creates a new object such as a host or task

A -type of objecttasktype queues a task, and FOG answers that with an EMPTY
body: 200 and two bytes, "".
That is not a placeholder and not a failure -- the
task really is created, and GET /task/current will show it.
Verified against a
live 1.6 server twice, at beta.3860 and beta.3894.
If you need the task's id,
read it back from /task/current; the create response does not carry one.

## EXAMPLES

### EXAMPLE 1
```
$hostID = 1234; $json = (@{"taskTypeID"='12';"deploySnapins"="-1";} | ConvertTo-Json); $result = New-FogObject -type objecttasktype -coreTaskObject host -jsonData $json -IDofObject "$hostID"; $result;
```

Would create a new fog object of a start all snapins task.

Expected output:
""

## PARAMETERS

### -type
the type of api object, either objecttasktype or object

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -jsonData
json data in json string for api call

```yaml
Type: Object
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -IDofObject
the id of the object

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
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
