---
external help file: FogApi-help.xml
Module Name: FogApi
online version: https://fogapi.readthedocs.io/en/latest/commands/Add-FogTypeName
schema: 2.0.0
---

# Add-FogTypeName

## SYNOPSIS
Stamps a PSTypeName onto what a getter returns.

## SYNTAX

```
Add-FogTypeName [[-InputObject] <Object>] [-TypeName] <String> [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

## DESCRIPTION
Type data attaches behaviour to a type NAME, and an object carries no name until
something puts one there.
So a \<Type\> block, an Update-TypeData call and a
format file are all inert until this runs -- which is why the stamp is its own
phase and not a detail of the one that writes the type data.

Before this, exactly one cmdlet in the module stamped anything: Get-FogHost
inserted FogApi.Host by hand.
Every other getter returned a bare PSCustomObject,
so Register-FogTypeData's display set, ToString, Refresh/Deploy/Cancel methods
and SysUuid property applied to host and nothing else.

The stamp is additive -- Insert(0, ...) in front of the existing type names
rather than replacing them -- so nothing that tests for PSCustomObject stops
working.
Which is the whole reason FOG objects are modelled with type data
instead of classes: the server returns host with 39 fields where the schema
declares 30, and a class would have to drop the other nine or move them to a
catch-all, breaking every caller's property path invisibly.
A type name asserts
nothing about fields, so nothing moves.

Passes the object straight through, so it wraps a return without changing it.
Collections are stamped element by element, because that is where the name has
to be for Format-Table to pick up a format definition.

## EXAMPLES

### EXAMPLE 1
```
Add-FogTypeName -InputObject (Get-FogObject -type object -coreObject printer -IDofObject 1) -TypeName 'FogApi.Printer'
```

Returns the printer, carrying FogApi.Printer as its first type name.

## PARAMETERS

### -InputObject
What to stamp.
Anything, including $null and collections.

```yaml
Type: Object
Parameter Sets: (All)
Aliases:

Required: False
Position: 1
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -TypeName
The name to insert, e.g.
FogApi.Printer.

```yaml
Type: String
Parameter Sets: (All)
Aliases:

Required: True
Position: 2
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
