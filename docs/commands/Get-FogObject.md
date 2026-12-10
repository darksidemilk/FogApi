---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogObject
schema: 2.0.0
---

# Get-FogObject

## SYNOPSIS
Gets a fog object via the api

## SYNTAX

```
Get-FogObject [[-type] <String>] [[-jsonData] <Object>] [[-IDofObject] <String>] [-First <Int32>]
 [-Skip <Int32>] [-PageSize <Int32>] [-NoAutoPage] [-subPath <String>] [-Filter <Hashtable>]
 [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Gets a object, objecactivetasktype, or performs a search via the api
Once a type has been selected the next parameter is dynamically added
along with a tab completable list of options.
i.e type of object will add the coreobject parameter 
Note that getting a fog object is similar but different from searching aka finding a fog object.
Use Find-FogObject for searching

## EXAMPLES

### EXAMPLE 1
```
Get-FogObject -type object -coreObject host
```

This will get all hosts from the fog server.
This will get all the hosts.

Expected output:
{ "count": 1, "data": \[ { "name": "MeowMachine", "id": 42 } \] }

### EXAMPLE 2
```
Get-FogObject -type objectactivetasktype -coreActiveTaskObject task
```

This will get all the active tasks from the fog server which is in the objectactivetasktype type of object.

### EXAMPLE 3
```
Get-FogObject -type object -coreObject host -First 5
```

This will get only the first 5 hosts, stopping once it has them instead of paging through every host.

Expected output:
{ "count": 1, "data": \[ { "name": "MeowMachine", "id": 42 } \] }

### EXAMPLE 4
```
Get-FogObject -type object -coreObject host -subPath count
```

Asks the server how many hosts there are without transferring any of them.
Reports the true filtered total and ignores paging.

Expected output:
{ "total": 1 }

### EXAMPLE 5
```
Get-FogObject -type object -coreObject host -subPath names
```

Returns id and name pairs only.
Unpaged and uncapped server side, so this is the cheap
way to enumerate a large table when the other fields are not needed.

Expected output:
\[ { "id": 42, "name": "MeowMachine" } \]

### EXAMPLE 6
```
Get-FogObject -type object -coreObject tasklog -Filter @{ hostID = 42 }
```

Returns only the taskLog rows for host 42, filtered by the server rather than
after the fact.
Expected output:
{ "id": 1, "hostID": 42, "hostName": "MeowMachine", "imageName": "Win-10-21H2" }

### EXAMPLE 7
```
Get-FogObject -type object -coreObject tasklog -Filter @{ hostID = 42 } -subPath count
```

Returns how many taskLog rows host 42 has, without transferring any of them.
The filter applies to count, names and ids as well as to the list itself.
Expected output:
{ "total": 3 }

## PARAMETERS

### -type
the type of object to get can be "objectactivetasktype" or "object", object is for most items, the other is for getting active tasks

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

### -jsonData
the json data in json string format if required

```yaml
Type: Object
Parameter Sets: (All)
Aliases:

Required: False
Position: 3
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -IDofObject
the specific id of the object to get

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 4
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -First
only return the first n objects.
Stops requesting further pages once satisfied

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

### -Skip
skip the first n objects, i.e.
start paging at this offset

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

### -PageSize
how many rows to request per api call when auto paging.
Defaults to 1000

```yaml
Type: Int32
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: 1000
Accept pipeline input: False
Accept wildcard characters: False
```

### -NoAutoPage
make a single request and return the raw api envelope untouched instead of auto paging

```yaml
Type: SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -subPath
one of the cheap per-class sub-routes: count, names or ids.
FOG 1.6 only.
These are unpaged and are returned exactly as the server sends them, because none of them
carries a list envelope: count answers {"total":N}, names a bare array of id/name pairs,
and ids a bare array of integers.
names and ids have no LIMIT applied server side at all,
which makes them the cheap way to enumerate a large table when you only need identifiers.
Cannot be combined with IDofObject - these are routes on the class, not on one object.
FOG 1.5 does not serve any of them and will answer with an error.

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

### -Filter
Server side column filter, as a hashtable of field/value pairs ANDed together.
An array value matches any of its parts.
Only fields the class declares are
accepted; the server answers 400 naming the key otherwise, and refuses
credential fields outright.

Requires FOG 1.6.0-beta.3894 or later, the release that began advertising
?filter= in its OpenAPI document.
Earlier servers ignore the parameter and
return the whole list, so check Test-FogVerAbove1dot6 and the server version
if you need to be certain a filter was applied rather than assumed.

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
FOG 1.6 caps any unbounded list request at 10000 rows (MAX_ROWS), so a plain list call silently
returned a partial result.
This function now always sends explicit start/length paging params and
follows the servers nextUrl until it is null, so every object is returned.
FOG 1.5 has no paging and ignores the params, returning its whole list in one response, in which
case First/Skip are applied client side instead.

## RELATED LINKS
