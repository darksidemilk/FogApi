---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/ConvertTo-FogJsonBody
schema: 2.0.0
---

# ConvertTo-FogJsonBody

## SYNOPSIS
Normalises a request body to the JSON string Invoke-FogApi sends.

## SYNTAX

```
ConvertTo-FogJsonBody [[-Body] <Object>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
The L1 cmdlets have always documented their body as a JSON string the caller
composes:

    Update-FogObject -type object -coreObject host -IDofObject $h.id \`
        -jsonData ($h | Select-Object aduser | ConvertTo-Json -Compress)

That ceremony is the thing Phase 2 removes.
New-FogObject and Update-FogObject
declare -jsonData as \[Object\], so a hashtable or an object could always be
PASSED -- but Invoke-FogApi's own -jsonData is \[string\], and splatting a
hashtable into a \[string\] parameter does not fail, it stringifies.
The body on
the wire became the literal text "System.Collections.Hashtable" and the server
answered with a validation error about missing fields, which reads like a bug in
the payload rather than in the plumbing.

So the conversion has to happen before the splat, which is what this does.
Invoke-FogApi stays the single HTTP choke point taking a string, and the two L1
cmdlets stop caring what shape they were handed:

    string        passed through untouched -- it is already JSON, and
                  re-serialising it would double-encode
    FogTaskRequest  ToJson(), the FOG 1.6 spelling of the task body
    hashtable     ConvertTo-Json
    PSCustomObject  ConvertTo-Json
    $null         $null, so Invoke-FogApi still drops the body for a GET

There is no server-version branch to make here.
FOG 1.5's Route::task() reads
the same eight fields 1.6 declares, so one body serves both and this never needs
to ask which version it is talking to.

-Depth 10 because a host carries nested inventory, image and hostscreen objects
and ConvertTo-Json's default of 2 silently renders anything deeper as the type
name.
-Compress only to keep request logs readable.

## EXAMPLES

### EXAMPLE 1
```
ConvertTo-FogJsonBody -Body @{ name = 'somehost' }
```

Returns {"name":"somehost"}.

## PARAMETERS

### -Body
The body to normalise.

```yaml
Type: Object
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

### System.String
## NOTES

## RELATED LINKS
