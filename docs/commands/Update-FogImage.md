---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Update-FogImage
schema: 2.0.0
---

# Update-FogImage

## SYNOPSIS
Updates a image.

## SYNTAX

```
Update-FogImage [-id] <Object> [-name <String>] [-description <String>] [-path <String>] [-building <Int32>]
 [-size <String>] [-imageTypeID <Int32>] [-imagePartitionTypeID <Int32>] [-osID <Int32>] [-deployed <String>]
 [-format <String>] [-magnet <String>] [-protected <Int32>] [-compress <Int32>] [-isEnabled <String>]
 [-toReplicate <String>] [-srvsize <Int32>] [-settings <Hashtable>] [-ProgressAction <ActionPreference>]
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
Update-FogImage -id 1 -name 'Updated'
```

Updates the name of image 1.

Expected output:
{ "name": "Updated" }

## PARAMETERS

### -id
The id of the image to update.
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
Sets the name field (column imageName).
At most 40 characters.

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
Sets the description field (column imageDesc).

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

### -path
Sets the path field (column imagePath).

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

### -building
Sets the building field (column imageBuilding).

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

### -size
Sets the size field (column imageSize).
At most 255 characters.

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

### -imageTypeID
Sets the imageTypeID field (column imageTypeID).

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

### -imagePartitionTypeID
Sets the imagePartitionTypeID field (column imagePartitionTypeID).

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

### -osID
Sets the osID field (column imageOSID).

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

### -deployed
Sets the deployed field (column imageLastDeploy).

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

### -format
Sets the format field (column imageFormat).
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

### -magnet
Sets the magnet field (column imageMagnetUri).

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

### -protected
Sets the protected field (column imageProtect).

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

### -compress
Sets the compress field (column imageCompress).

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

### -isEnabled
Sets the isEnabled field (column imageEnabled).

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

### -toReplicate
Sets the toReplicate field (column imageReplicate).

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

### -srvsize
Sets the srvsize field (column imageServerSize).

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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'updateImage'
(PUT /image/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'image.edit' permission.

## RELATED LINKS
