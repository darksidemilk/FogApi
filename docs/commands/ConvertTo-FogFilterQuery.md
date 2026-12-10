---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/ConvertTo-FogFilterQuery
schema: 2.0.0
---

# ConvertTo-FogFilterQuery

## SYNOPSIS
Turns a -Filter hashtable into the query string FOG's list routes expect.

## SYNTAX

```
ConvertTo-FogFilterQuery [-Filter] <Hashtable> [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
FOG 1.6 accepts a server side column filter on the generic read routes --
list, count, names and ids -- as \`?filter=\<url encoded query string\>\`,
documented as components.parameters.filter in the OpenAPI document from
1.6.0-beta.3894 onward.

The wire format is a query string nested inside one query parameter:
field=value, joined with &, ANDed together.
So the whole thing has to be
encoded once as a unit, which is fiddly enough by hand that asking callers
to do it would guarantee mistakes.
A hashtable is what a PowerShell caller
already reaches for, so this takes @{ hostID = 154 } and produces
filter=hostID%3D154.

An array value becomes a comma separated list, because that is what the
server treats as "match any of these" -- Route::handleWhereItems() splits
on commas before it builds the where clause.

Only fields the class declares are accepted by the server.
Anything else
answers 400 naming the offending key, and credential fields are refused
outright, so there is nothing to validate here that the server does not
validate better.
This deliberately does not keep a copy of the field list:
a stale local copy would reject a filter the server would have accepted.

## EXAMPLES

### EXAMPLE 1
```
ConvertTo-FogFilterQuery -Filter @{ hostID = 154 }
```

Returns: filter=hostID%3D154

### EXAMPLE 2
```
ConvertTo-FogFilterQuery -Filter @{ hostID = 154; type = 'error' }
```

Returns filter= with hostID=154&type=error encoded as one value.

### EXAMPLE 3
```
ConvertTo-FogFilterQuery -Filter @{ stateID = @(1,3) }
```

Returns filter= with stateID=1,3 encoded, which the server reads as
"stateID is either 1 or 3".

## PARAMETERS

### -Filter
Field/value pairs to filter on.
Values may be arrays.

```yaml
Type: Hashtable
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

### System.String
## NOTES

## RELATED LINKS
