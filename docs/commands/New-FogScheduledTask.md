---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/New-FogScheduledTask
schema: 2.0.0
---

# New-FogScheduledTask

## SYNOPSIS
Creates a scheduledtask.

## SYNTAX

```
New-FogScheduledTask [[-name] <String>] [[-description] <String>] [-type] <String> [-taskTypeID] <Int32>
 [[-minute] <String>] [[-hour] <String>] [[-dayOfMonth] <String>] [[-month] <String>] [[-dayOfWeek] <String>]
 [[-isGroupTask] <String>] [-hostID] <Int32> [[-shutdown] <String>] [[-other1] <String>] [[-other2] <String>]
 [[-other3] <String>] [[-other4] <String>] [[-other5] <String>] [[-scheduleTime] <Int32>]
 [[-isActive] <String>] [[-imageID] <Int32>] [[-settings] <Hashtable>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Creates a new scheduledtask object.
Every writable field of the class is a named
parameter, with the length and value constraints the server itself declares.
Use -settings for a field a newer server has added that this module does not
yet know about.

## EXAMPLES

### EXAMPLE 1
```
New-FogScheduledTask -type 'example' -taskTypeID 1 -hostID 1
```

Creates a scheduledtask and returns the created object.

Expected output:
{ "id": 1, "type": "example", "taskTypeID": 1, "hostID": 1 }

## PARAMETERS

### -name
Sets the name field (column stName).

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

### -description
Sets the description field (column stDesc).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -type
Sets the type field (column stType).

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

### -taskTypeID
Sets the taskTypeID field (column stTaskTypeID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 4
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -minute
Sets the minute field (column stMinute).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 5
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -hour
Sets the hour field (column stHour).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 6
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -dayOfMonth
Sets the dayOfMonth field (column stDOM).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 7
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -month
Sets the month field (column stMonth).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -dayOfWeek
Sets the dayOfWeek field (column stDOW).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -isGroupTask
Sets the isGroupTask field (column stIsGroup).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 10
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -hostID
Sets the hostID field (column stGroupHostID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 11
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -shutdown
Sets the shutdown field (column stShutDown).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 12
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other1
Sets the other1 field (column stOther1).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 13
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other2
Sets the other2 field (column stOther2).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 14
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other3
Sets the other3 field (column stOther3).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 15
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other4
Sets the other4 field (column stOther4).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 16
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other5
Sets the other5 field (column stOther5).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 17
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -scheduleTime
Sets the scheduleTime field (column stDateTime).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 18
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -isActive
Sets the isActive field (column stActive).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 19
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -imageID
Sets the imageID field (column stImageID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 20
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -settings
A hashtable of raw field values, merged over the named parameters.
An escape hatch for fields not yet modelled.

```yaml
Type: Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: 21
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'createScheduledtask'
(POST /scheduledtask) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'task.create' permission.

## RELATED LINKS
