---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Get-FogPagedResult
schema: 2.0.0
---

# Get-FogPagedResult

## SYNOPSIS
Walks a fog 1.6 paged list endpoint and returns every row as a single assembled result

## SYNTAX

```
Get-FogPagedResult [-uriPath] <String> [[-Method] <String>] [-jsonData <String>] [-First <Int32>]
 [-Skip <Int32>] [-PageSize <Int32>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
FOG 1.6 added DataTables style paging to its list routes.
An unbounded request is silently capped
at MAX_ROWS (10000) by FOGManagerController::limit(), so any list call that sends no paging params
returns a partial result with no error.
This helper always sends explicit start and length params
and then follows the servers nextUrl until it is null, assembling every page into one result.

Termination is driven purely by nextUrl.
The recordsFiltered count is deliberately not used because
the site plugin rewrites it to the post scoping count for site restricted users, and the truncated
flag is deliberately not used because the server only sets it when it imposed the cap itself, which
never happens once we send our own paging params.

FOG 1.5 has no paging and ignores the query string, so it returns its entire list in one response
with no nextUrl property.
In that case the loop exits after one pass and First/Skip are applied
client side so behaviour is identical across versions from the callers point of view.

## EXAMPLES

### EXAMPLE 1
```
Get-FogPagedResult -uriPath host
```

This will request host?start=0&length=1000 and keep following nextUrl until every host is collected.

Expected output:
{ "count": 1, "data": \[ { "name": "MeowMachine", "id": 42 } \] }

### EXAMPLE 2
```
(Get-FogPagedResult -uriPath tasklog -First 50).data
```

Gets the 50 most recent imaging log entries without walking the whole table, which on a server
with any history is the difference between one request and dozens.

## PARAMETERS

### -uriPath
the api path to page through, without a query string, e.g.
host or tasklog

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -Method
the http method, defaults to GET.
Only list shaped routes page

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: False
Position: 2
Default value: GET
Accept pipeline input: False
Accept wildcard characters: False
```

### -jsonData
a request body, if the route needs one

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

### -First
only return the first n objects, stops requesting pages once satisfied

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
start paging at this row offset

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
rows to request per api call, defaults to 1000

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
The page is advanced by the number of rows actually returned rather than by the requested length,
because the expand path forces length to EXPAND_MAX_ITEMS (2500) server side and so can hand back a
smaller page than was asked for.

Public because it is useful on its own: Get-FogObject covers the core objects, but a route it does
not model, or one reached with a filter or expand segment, still needs paging, and hand rolling the
nextUrl walk per caller is how partial results creep back in.

## RELATED LINKS
