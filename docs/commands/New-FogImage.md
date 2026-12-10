---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/New-FogImage
schema: 2.0.0
---

# New-FogImage

## SYNOPSIS
Creates a image.

## SYNTAX

```
New-FogImage [-name] <String> [[-description] <String>] [-path] <String> [[-building] <Int32>]
 [[-size] <String>] [-imageTypeID] <Int32> [[-imagePartitionTypeID] <Int32>] [-osID] <Int32>
 [[-deployed] <String>] [[-format] <String>] [[-magnet] <String>] [[-protected] <Int32>] [[-compress] <Int32>]
 [[-isEnabled] <String>] [[-toReplicate] <String>] [[-srvsize] <Int32>] [[-settings] <Hashtable>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Creates a new image object.
Every writable field of the class is a named
parameter, with the length and value constraints the server itself declares.
Use -settings for a field a newer server has added that this module does not
yet know about.

## EXAMPLES

### EXAMPLE 1
```
New-FogImage -name 'ExampleImage' -path 'example' -imageTypeID 1 -osID 1
```

Creates a image and returns the created object.

Expected output:
{ "id": 1, "name": "ExampleImage", "path": "example", "imageTypeID": 1, "osID": 1 }

## PARAMETERS

### -name
Sets the name field (column imageName).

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

### -description
Sets the description field (column imageDesc).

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

### -path
Sets the path field (column imagePath).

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

### -building
Sets the building field (column imageBuilding).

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

### -size
Sets the size field (column imageSize).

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

### -imageTypeID
Sets the imageTypeID field (column imageTypeID).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: True
Position: 6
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
Position: 7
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

Required: True
Position: 8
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
Position: 9
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -format
Sets the format field (column imageFormat).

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

### -magnet
Sets the magnet field (column imageMagnetUri).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 11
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
Position: 12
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
Position: 13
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
Position: 14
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
Position: 15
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
Position: 16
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
Position: 17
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'createImage'
(POST /image) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'image.create' permission.

## RELATED LINKS
