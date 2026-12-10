---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Update-FogMulticastSession
schema: 2.0.0
---

# Update-FogMulticastSession

## SYNOPSIS
Updates a multicastsession.

## SYNTAX

```
Update-FogMulticastSession [-id] <Object> [-name <String>] [-port <Int32>] [-logpath <String>]
 [-image <String>] [-clients <Int32>] [-sessclients <Int32>] [-interface <String>] [-starttime <String>]
 [-percent <Int32>] [-stateID <Int32>] [-completetime <String>] [-isDD <Int32>] [-storagegroupID <Int32>]
 [-shutdown <String>] [-maxwait <Int32>] [-senderpid <Int32>] [-sendernode <Int32>] [-senderstart <String>]
 [-anon5 <String>] [-settings <Hashtable>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Sends only the fields you name.
FOG merges an edit into the existing row, so
an unbound parameter is left alone rather than blanked -- which is why this
builds its payload from $PSBoundParameters rather than from every parameter.

## EXAMPLES

### EXAMPLE 1
```
Update-FogMulticastSession -id 1 -name 'Updated'
```

Updates the name of multicastsession 1.

Expected output:
{ "name": "Updated" }

## PARAMETERS

### -id
The id of the multicastsession to update.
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
Sets the name field (column msName).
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

### -port
Sets the port field (column msBasePort).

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

### -logpath
Sets the logpath field (column msLogPath).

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

### -image
Sets the image field (column msImage).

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

### -clients
Sets the clients field (column msClients).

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

### -sessclients
Sets the sessclients field (column msSessClients).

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

### -interface
Sets the interface field (column msInterface).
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

### -starttime
Sets the starttime field (column msStartDateTime).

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

### -percent
Sets the percent field (column msPercent).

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
Sets the stateID field (column msState).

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

### -completetime
Sets the completetime field (column msCompleteDateTime).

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

### -isDD
Sets the isDD field (column msIsDD).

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
Sets the storagegroupID field (column msNFSGroupID).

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
Sets the shutdown field (column msShutdown).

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

### -maxwait
Sets the maxwait field (column msMaxwait).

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

### -senderpid
Sets the senderpid field (column msSenderPID).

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

### -sendernode
Sets the sendernode field (column msSenderNode).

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

### -senderstart
Sets the senderstart field (column msSenderStart).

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

### -anon5
Sets the anon5 field (column msAnon5).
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'updateMulticastsession'
(PUT /multicastsession/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'task.edit' permission.

## RELATED LINKS
