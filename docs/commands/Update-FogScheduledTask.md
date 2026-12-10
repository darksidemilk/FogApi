---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Update-FogScheduledTask
schema: 2.0.0
---

# Update-FogScheduledTask

## SYNOPSIS
Updates a scheduledtask.

## SYNTAX

```
Update-FogScheduledTask [-id] <Object> [-name <String>] [-description <String>] [-type <String>]
 [-taskTypeID <Int32>] [-minute <String>] [-hour <String>] [-dayOfMonth <String>] [-month <String>]
 [-dayOfWeek <String>] [-isGroupTask <String>] [-hostID <Int32>] [-shutdown <String>] [-other1 <String>]
 [-other2 <String>] [-other3 <String>] [-other4 <String>] [-other5 <String>] [-scheduleTime <Int32>]
 [-isActive <String>] [-imageID <Int32>] [-settings <Hashtable>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Sends only the fields you name.
FOG merges an edit into the existing row, so
an unbound parameter is left alone rather than blanked -- which is why this
builds its payload from $PSBoundParameters rather than from every parameter.

## EXAMPLES

### EXAMPLE 1
```
Update-FogScheduledTask -id 1 -name 'Updated'
```

Updates the name of scheduledtask 1.

Expected output:
{ "name": "Updated" }

## PARAMETERS

### -id
The id of the scheduledtask to update.
Accepts an id or an object with an id property, and binds from the pipeline.

```yaml
Type: Object
Parameter Sets: (All)
Aliases: IDofObject

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName, ByValue)
Accept wildcard characters: False
```

### -name
Sets the name field (column stName).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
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
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -type
Sets the type field (column stType).
At most 24 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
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

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -minute
Sets the minute field (column stMinute).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -hour
Sets the hour field (column stHour).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -dayOfMonth
Sets the dayOfMonth field (column stDOM).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -month
Sets the month field (column stMonth).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -dayOfWeek
Sets the dayOfWeek field (column stDOW).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -isGroupTask
Sets the isGroupTask field (column stIsGroup).
At most 2 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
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

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -shutdown
Sets the shutdown field (column stShutDown).
At most 2 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other1
Sets the other1 field (column stOther1).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other2
Sets the other2 field (column stOther2).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other3
Sets the other3 field (column stOther3).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other4
Sets the other4 field (column stOther4).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -other5
Sets the other5 field (column stOther5).
At most 240 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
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
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -isActive
Sets the isActive field (column stActive).
At most 2 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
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
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -settings
A hashtable of raw field values, merged over the named parameters.

```yaml
Type: Hashtable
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'updateScheduledtask'
(PUT /scheduledtask/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'task.edit' permission.

## RELATED LINKS
