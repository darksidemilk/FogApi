---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogLocalIdentity
schema: 2.0.0
---

# Get-FogLocalIdentity

## SYNOPSIS
Gets the identifying details of the machine this command is running on

## SYNTAX

```
Get-FogLocalIdentity [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns the uuid, primary mac address and hostname of the local machine, which are the three
terms Get-FogHost matches against when it is called with no search parameters.

This is the single place in the module that knows how to ask an operating system who it is.
Keeping it here means the workflow functions above it stay platform agnostic, and means the
windows and posix implementations can be fixed independently of everything that consumes them.

On windows the details come from CIM.
On linux and mac they come from the dmi tables under
/sys/class/dmi/id and the interface list under /sys/class/net.
Any value that cannot be
determined is returned as $null rather than as an empty string, so callers can tell "unknown"
apart from "known to be blank" - Get-FogHost relies on that distinction, because a null search
term that is treated as a real one matches the wrong host.

## EXAMPLES

### EXAMPLE 1
```
Get-FogLocalIdentity
```

Returns the uuid, mac address and hostname of the current machine.

Expected output:
{ "uuid": "4C4C4544-0032-3010-8043-B4C04F435931", "hostName": "MeowMachine" }

## PARAMETERS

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
The bogus 12345678-9012-3456-7890-abcdefabcdef uuid is a known placeholder some vendors ship in
smbios.
When it is seen on windows the real value is pulled from the CIM qualifiers instead;
on posix it is treated as unknown, since there is no equivalent second source.

## RELATED LINKS
