---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/ConvertFrom-WinEfiLoadOption
schema: 2.0.0
---

# ConvertFrom-WinEfiLoadOption

## SYNOPSIS
Parses the raw bytes of a uefi Boot#### variable into a usable object

## SYNTAX

```
ConvertFrom-WinEfiLoadOption [-bytes] <Byte[]> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Decodes an EFI_LOAD_OPTION:

    UINT32           Attributes
    UINT16           FilePathListLength
    CHAR16           Description\[\]      - null terminated
    EFI_DEVICE_PATH  FilePathList\[\]     - FilePathListLength bytes
    UINT8            OptionalData\[\]

and walks the device path nodes to decide whether the entry boots from the network,
which stack it uses, and which nic it belongs to.

Deciding by device path rather than by description is the whole point.
"UEFI PXEv4",
"Network Boot", "EFI Network 0", "IBA GE Slot 0100 v1550" and "Onboard NIC (IPV4)"
are the same thing under different names, in whatever language the firmware shipped
in, and vendors keep inventing new ones.
The bytes state the fact that the string
only hints at.

Returns null when the bytes are too short or malformed to be a load option.
A
malformed entry is deliberately not reported as "not a network option", because
silently treating a truncated variable as "no pxe here" is how a machine that could
have netbooted gets reported as one that cannot.

## EXAMPLES

### EXAMPLE 1
```
ConvertFrom-WinEfiLoadOption (Get-WinEfiVariable 'Boot0003')
```

Returns an object with Description, Active, Network, IPv4, IPv6 and MacAddress

## PARAMETERS

### -bytes
The raw value of a Boot#### firmware variable

```yaml
Type: Byte[]
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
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
Private helper for Get-WinNetBootOption.

## RELATED LINKS
