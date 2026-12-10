---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Register-FogTypeData
schema: 2.0.0
---

# Register-FogTypeData

## SYNOPSIS
Registers Extended Type System type data for FOG object types.

## SYNTAX

```
Register-FogTypeData [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
This is how FogApi models FOG objects: a type name stamped onto the object the
server actually returned, with display sets and methods hung off that name via
type data.
Real PowerShell classes were prototyped against this and lost -- see
CONTEXT-api-coverage-plan.md, "Typed objects", for the comparison and why.

The short version: a class has to declare its fields, and the OpenAPI schema
does not describe the whole response (a host is 39 fields against 30 declared),
so a class either drops the difference or relocates it to a catch-all and breaks
every existing caller's property paths.
Type data asserts nothing about fields,
so nothing moves and nothing is lost.

Type names are namespaced under 'FogApi.' on purpose.
Type data is registered
into the session's type table, not the module's, so it outlives Remove-Module
and an unqualified 'Host' would be a land grab on a very common word.

Called once from FogApi.psm1 at import, and re-emitted at the end of the built
psm1 by invoke-modulebuild.ps1 because that file is generated and does not
inherit the source psm1's body.
-Force on every registration makes a re-import
idempotent rather than an error.

## EXAMPLES

### Example 1
```powershell
PS C:\> {{ Add example code here }}
```

{{ Add example description here }}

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

## RELATED LINKS
