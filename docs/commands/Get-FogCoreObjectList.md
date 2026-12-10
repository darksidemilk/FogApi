---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogCoreObjectList
schema: 2.0.0
---

# Get-FogCoreObjectList

## SYNOPSIS
The -coreObject ValidateSet values for a given fog version.

## SYNTAX

```
Get-FogCoreObjectList [[-version] <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
GENERATED FILE.
Do not edit.
Rebuild with spec/tools/New-FogCoreObjectList.ps1.

Any version that is not 1.5 (1.6, 1.7 and later) gets the current list.
It is
every route class the server serves, taken from
spec/fog-api-spec.json, which is built from the server's own OpenAPI document.
It used to be typed into Get-DynmicParam and had drifted by seven classes --
role, rolepermission, roleuserassociation, roleusergroupassociation, usergroup,
usergroupmember and filedeletequeue -- which made every L1 call for those fail
during parameter binding rather than at the server.

Two entries are not route classes and are kept deliberately, because removing a
ValidateSet entry breaks callers while adding one never does:

  unisearch        Find-FogObject's sentinel for a universal search
  siteassociation  a spelling older callers may already pass

syncpath and syncpathassociation were added by hand for FOG 1.7.0, which routes
both; it is the first release to.
The current list is then every class FOG 1.7.0
routes, plus the kept entries below.

The 1.6 list was last edited by hand (FOG 1.6.1.43, fogproject PR #2208):
fourteen classes added, including regprofile.
The generator could not run
against that FOG: dump-openapi.php still expects lib/fog, and the server's
operationIds are now Class_Action, which Build-FogApiSpec.ps1 does not parse.
hostscreensetting is kept although the server no longer routes it, because
Get-FogHostScreenSetting still ships; a regeneration would drop both.

The 1.5 list is hand-maintained: that line ships no schema manifest, so there is
nothing to generate it from, and a generated one would be a guess.

## EXAMPLES

### EXAMPLE 1
```
Get-FogCoreObjectList -version '1.6.0'
```

Returns the current class names.
'1.7.0' and later return the same list.

### EXAMPLE 2
```
Get-FogCoreObjectList -version '1.5.10'
```

Returns the 1.5 class names.

## PARAMETERS

### -version
The fog version string, as Get-FogVersion reports it.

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

## RELATED LINKS
