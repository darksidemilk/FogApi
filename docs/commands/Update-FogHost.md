---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Update-FogHost
schema: 2.0.0
---

# Update-FogHost

## SYNOPSIS
Updates a host.

## SYNTAX

```
Update-FogHost [-id] <Object> [-name <String>] [-description <String>] [-ip <String>] [-imageID <Int32>]
 [-building <Int32>] [-deployed <String>] [-useAD <String>] [-ADDomain <String>] [-ADOU <String>]
 [-ADUser <String>] [-ADPass <String>] [-ADPassLegacy <String>] [-productKey <String>] [-printerLevel <String>]
 [-kernelArgs <String>] [-kernel <String>] [-kernelDevice <String>] [-init <String>] [-pending <String>]
 [-pingstatus <String>] [-pingmethod <String>] [-lastping <String>] [-lastcheckin <String>]
 [-biosexit <String>] [-efiexit <String>] [-enforce <String>] [-tokenlock <Int32>] [-settings <Hashtable>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Sends only the fields you name.
FOG merges an edit into the existing row, so
an unbound parameter is left alone rather than blanked -- which is why this
builds its payload from $PSBoundParameters rather than from every parameter.

## EXAMPLES

### EXAMPLE 1
```
Update-FogHost -id 1 -name 'Updated'
```

Updates the name of host 1.

Expected output:
{ "name": "Updated" }

## PARAMETERS

### -id
The id of the host to update.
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
Sets the name field (column hostName).
At most 15 characters.

```yaml
Type: String
Parameter Sets: (All)
Aliases: hostName

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -description
Sets the description field (column hostDesc).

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

### -ip
Sets the ip field (column hostIP).
At most 25 characters.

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
Sets the imageID field (column hostImage).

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

### -building
Sets the building field (column hostBuilding).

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
Sets the deployed field (column hostLastDeploy).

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

### -useAD
Sets the useAD field (column hostUseAD).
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

### -ADDomain
Sets the ADDomain field (column hostADDomain).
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

### -ADOU
Sets the ADOU field (column hostADOU).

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

### -ADUser
Sets the ADUser field (column hostADUser).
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

### -ADPass
Sets the ADPass field (column hostADPass).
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

### -ADPassLegacy
Sets the ADPassLegacy field (column hostADPassLegacy).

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

### -productKey
Sets the productKey field (column hostProductKey).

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

### -printerLevel
Sets the printerLevel field (column hostPrinterLevel).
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

### -kernelArgs
Sets the kernelArgs field (column hostKernelArgs).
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

### -kernel
Sets the kernel field (column hostKernel).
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

### -kernelDevice
Sets the kernelDevice field (column hostDevice).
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

### -init
Sets the init field (column hostInit).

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

### -pending
Sets the pending field (column hostPending).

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

### -pingstatus
Sets the pingstatus field (column hostPingCode).
At most 20 characters.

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

### -pingmethod
Sets the pingmethod field (column hostPingMethod).
At most 10 characters.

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

### -lastping
Sets the lastping field (column hostLastPing).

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

### -lastcheckin
Sets the lastcheckin field (column hostLastCheckin).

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

### -biosexit
Sets the biosexit field (column hostExitBios).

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

### -efiexit
Sets the efiexit field (column hostExitEfi).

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

### -enforce
Sets the enforce field (column hostEnforce).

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

### -tokenlock
Sets the tokenlock field (column hostInfoLock).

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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'updateHost'
(PUT /host/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'host.edit' permission.

## RELATED LINKS
