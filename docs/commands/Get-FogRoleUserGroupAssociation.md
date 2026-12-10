---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogRoleUserGroupAssociation
schema: 2.0.0
---

# Get-FogRoleUserGroupAssociation

## SYNOPSIS
Gets roleusergroupassociation objects from the fog server.

## SYNTAX

### all (Default)
```
Get-FogRoleUserGroupAssociation [-All] [-First <Int32>] [-Skip <Int32>] [-PageSize <Int32>] [-NoAutoPage]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byId
```
Get-FogRoleUserGroupAssociation [-id] <Object> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### byName
```
Get-FogRoleUserGroupAssociation [-name] <String> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### count
```
Get-FogRoleUserGroupAssociation [-Count] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### names
```
Get-FogRoleUserGroupAssociation [-NamesOnly] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

### ids
```
Get-FogRoleUserGroupAssociation [-IdsOnly] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
With no parameters, returns every roleusergroupassociation, the way Get-Process returns every
process.
-All says the same thing explicitly.
-id or -name narrows to one.

On FOG 1.6 a full list is paged automatically and every page is followed, so
the result is complete rather than capped at the server's row limit (10000 rows).

-name is a client side convenience: FOG has no get-by-name route, because the
router constrains the id segment to an integer.
It resolves through the class's
id/name listing, which is unpaged and uncapped, then fetches the match by id.
Two small requests rather than one large one.

-Count, -NamesOnly and -IdsOnly ask the cheaper questions the server can answer
without sending the rows.
All three are FOG 1.6 only.

## EXAMPLES

### EXAMPLE 1
```
Get-FogRoleUserGroupAssociation
```

Returns every roleusergroupassociation.

Expected output:
\[ { "id": 1, "name": "ExampleRoleusergroupassociation" } \]

### EXAMPLE 2
```
Get-FogRoleUserGroupAssociation -id 1
```

Returns one roleusergroupassociation by id.
Fields the list withholds are returned here.

Expected output:
{ "id": 1, "name": "ExampleRoleusergroupassociation" }

### EXAMPLE 3
```
Get-FogRoleUserGroupAssociation -name 'ExampleRoleusergroupassociation'
```

Returns one roleusergroupassociation by name.

Expected output:
{ "id": 1, "name": "ExampleRoleusergroupassociation" }

### EXAMPLE 4
```
Get-FogRoleUserGroupAssociation -Count
```

Asks how many roleusergroupassociation objects exist without transferring any of them.

Expected output:
{ "total": 1 }

### EXAMPLE 5
```
Get-FogRoleUserGroupAssociation -NamesOnly
```

Returns id and name pairs only.

Expected output:
\[ { "id": 1, "name": "ExampleRoleusergroupassociation" } \]

### EXAMPLE 6
```
Get-FogRoleUserGroupAssociation -IdsOnly
```

Returns just the ids, the cheapest way to enumerate roleusergroupassociation.

Expected output:
\[ 1 \]

## PARAMETERS

### -id
The id of a single roleusergroupassociation.
Accepts an id or an object with an id property, and binds from the pipeline.

```yaml
Type: Object
Parameter Sets: byId
Aliases: IDofObject

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByPropertyName, ByValue)
Accept wildcard characters: False
```

### -name
The name of a single roleusergroupassociation.
Resolved client side; a name matching nothing returns nothing, and an ambiguous one warns.

```yaml
Type: String
Parameter Sets: byName
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -All
Return every roleusergroupassociation.
The default when no other parameter is given.

```yaml
Type: SwitchParameter
Parameter Sets: all
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -First
Return at most this many objects.

```yaml
Type: Int32
Parameter Sets: all
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -Skip
Skip this many objects before returning any.

```yaml
Type: Int32
Parameter Sets: all
Aliases:

Required: False
Position: Named
Default value: 0
Accept pipeline input: False
Accept wildcard characters: False
```

### -PageSize
Rows to request per page.
Ignored on FOG 1.5, which does not page.

```yaml
Type: Int32
Parameter Sets: all
Aliases:

Required: False
Position: Named
Default value: 1000
Accept pipeline input: False
Accept wildcard characters: False
```

### -NoAutoPage
Return only the first page instead of following nextUrl.

```yaml
Type: SwitchParameter
Parameter Sets: all
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Count
Return only how many there are.
Ignores paging and reports the true total.

```yaml
Type: SwitchParameter
Parameter Sets: count
Aliases:

Required: True
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -NamesOnly
Return only id and name pairs.
Unpaged and uncapped server side.

```yaml
Type: SwitchParameter
Parameter Sets: names
Aliases:

Required: True
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -IdsOnly
Return only the ids, as a bare array.
Unpaged and uncapped server side.

```yaml
Type: SwitchParameter
Parameter Sets: ids
Aliases:

Required: True
Position: Named
Default value: False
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
Generated by spec/tools/New-FogApiFunctionFile.ps1 from operation 'indivRoleusergroupassociation'
(GET /roleusergroupassociation/{id}) in spec/fog-api-spec.json.
Edit the spec, not this file.
Requires the 'usergroup.view' permission.
FOG 1.6 only; FOG 1.5 does not serve this operation.

## RELATED LINKS
