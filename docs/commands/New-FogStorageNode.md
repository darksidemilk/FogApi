---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/New-FogStorageNode
schema: 2.0.0
---

# New-FogStorageNode

## SYNOPSIS
Creates a storagenode.

## SYNTAX

```
New-FogStorageNode [[-name] <String>] [[-description] <String>] [[-isMaster] <String>]
 [[-storagegroupID] <Int32>] [[-isEnabled] <String>] [[-isGraphEnabled] <String>] [-path] <String>
 [-ftppath] <String> [[-bitrate] <String>] [[-helloInterval] <String>] [[-snapinpath] <String>]
 [[-sslpath] <String>] [-ip] <String> [[-maxClients] <Int32>] [-user] <String> [[-interface] <String>]
 [[-bandwidth] <Int32>] [[-webroot] <String>] [[-graphcolor] <String>] [[-settings] <Hashtable>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Creates a new storagenode object.
Every writable field of the class is a named
parameter, with the length and value constraints the server itself declares.
Use -settings for a field a newer server has added that this module does not
yet know about.

## EXAMPLES

### EXAMPLE 1
```
New-FogStorageNode -path 'example' -ftppath 'example' -ip 'example' -user 'example'
```

Creates a storagenode and returns the created object.

Expected output:
{ "id": 1, "path": "example", "ftppath": "example", "ip": "example", "user": "example" }

## PARAMETERS

### -name
Sets the name field (column ngmMemberName).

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
Sets the description field (column ngmMemberDescription).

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

### -isMaster
Sets the isMaster field (column ngmIsMasterNode).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -storagegroupID
Sets the storagegroupID field (column ngmGroupID).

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

### -isEnabled
Sets the isEnabled field (column ngmIsEnabled).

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

### -isGraphEnabled
Sets the isGraphEnabled field (column ngmGraphEnabled).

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

### -path
Sets the path field (column ngmRootPath).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 7
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -ftppath
Sets the ftppath field (column ngmFTPPath).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 8
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -bitrate
Sets the bitrate field (column ngmMaxBitrate).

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

### -helloInterval
Sets the helloInterval field (column ngmHelloInterval).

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

### -snapinpath
Sets the snapinpath field (column ngmSnapinPath).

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

### -sslpath
Sets the sslpath field (column ngmSSLPath).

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

### -ip
Sets the ip field (column ngmHostname).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 13
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -maxClients
Sets the maxClients field (column ngmMaxClients).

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

### -user
Sets the user field (column ngmUser).

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 15
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -interface
Sets the interface field (column ngmInterface).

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

### -bandwidth
Sets the bandwidth field (column ngmBandwidthLimit).

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: 17
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -webroot
Sets the webroot field (column ngmWebroot).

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

### -graphcolor
Sets the graphcolor field (column ngmGraphColor).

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

### -settings
A hashtable of raw field values, merged over the named parameters.
An escape hatch for fields not yet modelled.

```yaml
Type: Hashtable
Parameter Sets: (All)
Aliases:

Required: False
Position: 20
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'createStoragenode'
(POST /storagenode) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'storagenode.create' permission.

## RELATED LINKS
