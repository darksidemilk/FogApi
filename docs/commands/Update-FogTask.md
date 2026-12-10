---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Update-FogTask
schema: 2.0.0
---

# Update-FogTask

## SYNOPSIS
Updates a task.

## SYNTAX

```
Update-FogTask [-id] <Object> [-name <String>] [-checkInTime <String>] [-hostID <Int32>] [-stateID <Int32>]
 [-isForced <String>] [-scheduledStartTime <String>] [-typeID <Int32>] [-storagegroupID <Int32>]
 [-storagenodeID <Int32>] [-NFSFailures <String>] [-NFSLastMemberID <Int32>] [-shutdown <String>]
 [-passreset <String>] [-isDebug <Int32>] [-imageID <Int32>] [-wol <String>] [-bypassbitlocker <String>]
 [-stateChangedTime <String>] [-settings <Hashtable>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Sends only the fields you name.
FOG merges an edit into the existing row, so
an unbound parameter is left alone rather than blanked -- which is why this
builds its payload from $PSBoundParameters rather than from every parameter.

## EXAMPLES

### EXAMPLE 1
```
Update-FogTask -id 1 -name 'Updated'
```

Updates the name of task 1.

Expected output:
{ "name": "Updated" }

## PARAMETERS

### -id
The id of the task to update.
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
Sets the name field (column taskName).
At most 250 characters.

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

### -checkInTime
Sets the checkInTime field (column taskCheckIn).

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
Sets the hostID field (column taskHostID).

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

### -stateID
Sets the stateID field (column taskStateID).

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

### -isForced
Sets the isForced field (column taskForce).
At most 1 characters.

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

### -scheduledStartTime
Sets the scheduledStartTime field (column taskScheduledStartTime).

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

### -typeID
Sets the typeID field (column taskTypeID).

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

### -storagegroupID
Sets the storagegroupID field (column taskNFSGroupID).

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

### -storagenodeID
Sets the storagenodeID field (column taskNFSMemberID).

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

### -NFSFailures
Sets the NFSFailures field (column taskNFSFailures).
At most 1 characters.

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

### -NFSLastMemberID
Sets the NFSLastMemberID field (column taskLastMemberID).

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
Sets the shutdown field (column taskShutdown).
At most 1 characters.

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

### -passreset
Sets the passreset field (column taskPassreset).
At most 250 characters.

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

### -isDebug
Sets the isDebug field (column taskIsDebug).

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

### -imageID
Sets the imageID field (column taskImageID).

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

### -wol
Sets the wol field (column taskWOL).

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

### -bypassbitlocker
Sets the bypassbitlocker field (column taskBypassBitlocker).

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

### -stateChangedTime
Sets the stateChangedTime field (column taskStateChangedTime).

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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'updateTask'
(PUT /task/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'task.edit' permission.

## RELATED LINKS
