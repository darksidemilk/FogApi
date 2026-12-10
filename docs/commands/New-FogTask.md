---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/New-FogTask
schema: 2.0.0
---

# New-FogTask

## SYNOPSIS
Creates a task.

## SYNTAX

```
New-FogTask [[-name] <String>] [[-checkInTime] <String>] [-hostID] <Int32> [[-stateID] <Int32>]
 [[-isForced] <String>] [[-scheduledStartTime] <String>] [-typeID] <Int32> [[-storagegroupID] <Int32>]
 [[-storagenodeID] <Int32>] [[-NFSFailures] <String>] [[-NFSLastMemberID] <Int32>] [[-shutdown] <String>]
 [[-passreset] <String>] [[-isDebug] <Int32>] [[-imageID] <Int32>] [[-wol] <String>]
 [[-bypassbitlocker] <String>] [[-stateChangedTime] <String>] [[-settings] <Hashtable>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Creates a new task object.
Every writable field of the class is a named
parameter, with the length and value constraints the server itself declares.
Use -settings for a field a newer server has added that this module does not
yet know about.

## EXAMPLES

### EXAMPLE 1
```
New-FogTask -hostID 1 -typeID 1
```

Creates a task and returns the created object.

Expected output:
{ "id": 1, "hostID": 1, "typeID": 1 }

## PARAMETERS

### -name
Sets the name field (column taskName).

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

### -checkInTime
Sets the checkInTime field (column taskCheckIn).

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

### -hostID
Sets the hostID field (column taskHostID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 3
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
Position: 4
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -isForced
Sets the isForced field (column taskForce).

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

### -scheduledStartTime
Sets the scheduledStartTime field (column taskScheduledStartTime).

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

### -typeID
Sets the typeID field (column taskTypeID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 7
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
Position: 8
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
Position: 9
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -NFSFailures
Sets the NFSFailures field (column taskNFSFailures).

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

### -NFSLastMemberID
Sets the NFSLastMemberID field (column taskLastMemberID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 11
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -shutdown
Sets the shutdown field (column taskShutdown).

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

### -passreset
Sets the passreset field (column taskPassreset).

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

### -isDebug
Sets the isDebug field (column taskIsDebug).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 14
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
Position: 15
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
Position: 16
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
Position: 17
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
Position: 18
Default value: None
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
Position: 19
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'createTask'
(POST /task) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'task.create' permission.

## RELATED LINKS
