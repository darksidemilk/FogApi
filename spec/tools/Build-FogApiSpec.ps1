#Requires -Version 5.1
<#
.SYNOPSIS
Resolves spec/openapi/fog-v1.json plus spec/overlay/fog-api-overlay.json into
the single flat spec every emitter reads.

.DESCRIPTION
Two inputs, and the split between them is the point.

spec/openapi/fog-v1.json is FOG describing itself -- every path, method, field,
type, length, enum, required flag and permission. It is regenerated from a
fogproject checkout (spec/tools/dump-openapi.php) and never hand-edited, so it
cannot drift from the server.

spec/overlay/fog-api-overlay.json is the judgement: what FogApi calls things,
which operations earn a typed cmdlet, which functions are hand-written and stay
that way, and where FOG 1.5 differs. It is small on purpose.

This script does the mechanical part between them -- noun casing, pluralisation,
verb selection, folding count/names/ids/join onto their host cmdlets, resolving
each operation to an L1 call -- and writes spec/fog-api-spec.json. Emitters read
only that file, so a Python or bash emitter never has to re-derive a naming rule
or re-read the OpenAPI document.

It validates rather than warns. Every one of these has bitten this repo or is
one rename away from doing so:

  - Every verb passes Get-Verb.
  - Every function name is unique across generated, thin-wrapper and
    hand-written sets.
  - Every hand-written and thin-wrapper name is a file that actually exists in
    FogApi/Public.
  - Every operationId an overlay entry claims exists in the snapshot.
  - Every tiered class exists in the snapshot, appears in exactly one tier, and
    every snapshot class is tiered.
  - Every tag that is not a class is in the overlay's fixedRouteTags.

A failure is a non-zero exit and no output file. A spec that builds but is wrong
is the failure mode worth spending strictness on: it becomes 300 wrong cmdlets.

.PARAMETER SpecRoot
The spec directory. Defaults to the one containing this script's parent.

.PARAMETER ModuleRoot
The FogApi module directory, used to confirm the registered functions exist.
Outside the FogApi repo, spec/tools/check-spec gives it from a pinned commit.

.PARAMETER OutFile
Where to write the resolved spec. Defaults to spec/fog-api-spec.json.

.PARAMETER PassThru
Also emit the resolved spec object to the pipeline.

.EXAMPLE
./spec/tools/Build-FogApiSpec.ps1

Rebuilds spec/fog-api-spec.json and prints a summary.

.EXAMPLE
./spec/tools/Build-FogApiSpec.ps1 -PassThru | Select-Object -ExpandProperty stats

Rebuilds and inspects the counts without reading the file back.
#>
[CmdletBinding()]
param (
    [string]$SpecRoot = (Split-Path -Parent (Split-Path -Parent $PSCommandPath)),
    [string]$ModuleRoot,
    [string]$OutFile,
    [switch]$PassThru
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $ModuleRoot) {
    $ModuleRoot = Join-Path (Split-Path -Parent $SpecRoot) 'FogApi'
}
if (-not $OutFile) {
    $OutFile = Join-Path $SpecRoot 'fog-api-spec.json'
}

$script:Problems = [System.Collections.Generic.List[string]]::new()
function Add-Problem { param([string]$Message) $script:Problems.Add($Message) }

# --- inputs ---------------------------------------------------------------

$openApiPath = Join-Path (Join-Path $SpecRoot 'openapi') 'fog-v1.json'
$overlayPath = Join-Path (Join-Path $SpecRoot 'overlay') 'fog-api-overlay.json'
foreach ($p in @($openApiPath, $overlayPath)) {
    if (-not (Test-Path -LiteralPath $p)) {
        throw "Missing spec input: $p"
    }
}

Write-Verbose "reading $openApiPath"
$oas = Get-Content -LiteralPath $openApiPath -Raw | ConvertFrom-Json
Write-Verbose "reading $overlayPath"
$overlay = Get-Content -LiteralPath $overlayPath -Raw | ConvertFrom-Json

# --- helpers --------------------------------------------------------------

function Get-OverlayKeys {
    <#
    Property names of an overlay object, minus the $comment/$schema annotations
    the file uses to document itself. JSON has no comments, so the convention is
    a $-prefixed key, and every walk over an overlay object has to skip them.
    #>
    param($Object)
    if ($null -eq $Object) { return @() }
    @($Object.PSObject.Properties.Name | Where-Object { $_ -notlike '$*' })
}

$approvedVerbs = @{}
Get-Verb | ForEach-Object { $approvedVerbs[$_.Verb] = $true }

$nounMap = @{}
foreach ($k in Get-OverlayKeys $overlay.naming.nouns) {
    $nounMap[$k] = $overlay.naming.nouns.$k
}
$pluralMap = @{}
foreach ($k in Get-OverlayKeys $overlay.naming.irregularPlurals) {
    $pluralMap[$k] = $overlay.naming.irregularPlurals.$k
}

function Resolve-Noun {
    <#
    The FogApi noun for a route class. Only irregular casings are listed in the
    overlay; anything else is the route name with its first letter capitalized,
    which is right for the 15 single-word classes and wrong for none of them.
    #>
    param([string]$Class)
    if ($nounMap.ContainsKey($Class)) { return $nounMap[$Class] }
    $Class.Substring(0, 1).ToUpperInvariant() + $Class.Substring(1)
}

function Resolve-PluralNoun {
    <#
    Plural list nouns are deliberate: Get-FogHosts, not Get-FogHost. It trips
    PSUseSingularNouns and matches the six list functions that already ship, so
    the analyzer rule is the thing that gives, not the convention.
    #>
    param([string]$Class)
    if ($pluralMap.ContainsKey($Class)) { return $pluralMap[$Class] }
    $noun = Resolve-Noun $Class
    if ($noun -cmatch '(s|x|z|ch|sh)$') { return $noun + 'es' }
    if ($noun -cmatch '[^aeiouAEIOU]y$') { return $noun.Substring(0, $noun.Length - 1) + 'ies' }
    $noun + 's'
}

function New-FunctionName {
    <#
    One rule, four renderings. Only the PowerShell rendering is built here; the
    spec stores verb and noun separately so the Python and bash emitters derive
    their own rather than munging this string.
    #>
    param([string]$Verb, [string]$Noun, [string]$Infix = '', [string]$Suffix = '')
    '{0}-{1}{2}{3}{4}' -f $Verb, $Infix, $overlay.naming.prefix, $Noun, $Suffix
}

# --- index the snapshot ---------------------------------------------------

# The generic per-class actions, mapped back to the router's route name. This
# is the inverse of OpenAPI::_operationAction() for the fifteen generic actions:
# the thirteen route shapes, plus classexport and classimport.
$actionToRoute = @{
    Get = 'indiv'; List = 'list'; Create = 'create'; Update = 'update'
    Delete = 'delete'; Search = 'search'; Join = 'join'; Count = 'count'
    ListId = 'ids'; ListName = 'names'; CreateTask = 'task'
    CancelTask = 'cancel'; ListActive = 'active'
    Export = 'classexport'; Import = 'classimport'
}

# Tier 5 names a fixed route by the router's route name; the snapshot knows it
# only as Group_Action. The inverse of the fixed-route entries in
# OpenAPI::_operationAction(), keyed to the operationId they produce.
$fixedRouteOpId = @{
    status = 'System_GetInfo'; openapi = 'System_GetOpenapi'
    export = 'System_Export'; unisearch = 'System_SearchAll'
    whoami = 'System_GetWhoami'; pendingmacs = 'Host_ListPendingMac'
    kernelUpdate = 'Kernel_List'; initrdUpdate = 'Initrd_List'
    bandwidth = 'System_GetBandwidth'; logfiles = 'Logfile_Get'
    settingsCacheView = 'SettingsCache_Get'
    settingsCacheFlush = 'SettingsCache_Flush'
    settingsCacheRefresh = 'SettingsCache_Refresh'
    snapinCreateWithFile = 'Snapin_CreateWithFile'
    uploadSnapinFiles = 'Storagegroup_UploadSnapinFile'
    webhookRotate = 'Webhook_Rotate'; webhookTest = 'Webhook_Test'
    webhookDeliveries = 'Webhook_ListDelivery'; webhookRedeliver = 'Webhook_Redeliver'
}

# Every tag is a route class, except 'system' and the ones the overlay declares
# in fixedRouteTags. Read before the loop below, which needs it to tell a generic
# operation from a fixed route filed under a tag.
$fixedRouteTags = @(Get-OverlayKeys $overlay.fixedRouteTags)
$snapshotTags = @($oas.tags | ForEach-Object { $_.name })
foreach ($tag in $fixedRouteTags) {
    if ($snapshotTags -notcontains $tag) {
        Add-Problem "fixedRouteTags lists '$tag', which is not a tag of the snapshot"
    }
    if (@($oas.components.schemas.PSObject.Properties.Name) -contains $tag) {
        Add-Problem "fixedRouteTags lists '$tag', but the snapshot has an object schema for it, so it is a route class and needs a tier"
    }
}
$snapshotClasses = @($snapshotTags | Where-Object { $_ -ne 'system' -and $fixedRouteTags -notcontains $_ } | Sort-Object)

$canonicalPathsOnly = @($overlay.canonicalPathsOnly.classes)
foreach ($class in $canonicalPathsOnly) {
    if ($snapshotClasses -notcontains $class) {
        Add-Problem "canonicalPathsOnly lists class '$class', which the snapshot does not have"
    }
}
foreach ($class in @($overlay.retiredClasses.classes)) {
    if ($snapshotClasses -contains $class) {
        Add-Problem "retiredClasses lists class '$class', which the snapshot has. Put it in a tier instead."
    }
}

# operationId -> { path, method, class, routeName, operation }
# Ordinal, so 'Macaddressassociation_List' does not match 'MACAddressAssociation_List'.
# FOG's group is the PHP short class name, and a wrong-cased id in the overlay
# must be reported rather than silently resolved.
$operations = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
$classOperations = @{}

foreach ($pathProp in $oas.paths.PSObject.Properties) {
    $path = $pathProp.Name
    foreach ($methodProp in $pathProp.Value.PSObject.Properties) {
        $method = $methodProp.Name
        if ($method -eq 'parameters') { continue }
        $op = $methodProp.Value
        $class = $op.tags[0]
        $opId = $op.operationId

        # FOG builds operationId as Group_Action (OpenAPI::_op(), fogproject
        # 21796e98e). For the generic per-class shapes the group is the class
        # and the action maps back to the router's route name through
        # $actionToRoute, the inverse of OpenAPI::_operationAction().
        #
        # Anything else is a "literal route", not an error: an action that is
        # not a generic shape (Group_JoinByName, Snapin_CreateWithFile, ...), or
        # a group that is not the tag (System_GetInfo). These are tier 5, named
        # individually, because a fixed path has no class shape to derive from.
        $routeName = $opId
        $literalRoute = $true
        $opParts = $opId -split '_', 2
        # Generic only when the group is the tag, the tag is a route class (so
        # Kernel_List and Logfile_Get stay literal) and the action is a shape.
        $isGeneric = $opParts.Count -eq 2
        if ($isGeneric) {
            $isGeneric = $opParts[0].ToLowerInvariant() -eq $class -and
                $snapshotClasses -contains $class -and
                $actionToRoute.ContainsKey($opParts[1])
        }
        if ($isGeneric) {
            $routeName = $actionToRoute[$opParts[1]]
            $literalRoute = $false
        }

        if ($operations.ContainsKey($opId)) {
            Add-Problem "duplicate operationId '$opId' ($path $method)"
        }
        $operations[$opId] = [pscustomobject]@{
            operationId = $opId
            path        = $path
            method      = $method.ToUpperInvariant()
            class       = $class
            routeName   = $routeName
            literalRoute = $literalRoute
            summary     = $op.summary
            description = $(if ($op.PSObject.Properties.Name -contains 'description') { $op.description } else { $null })
            permission  = $(if ($op.PSObject.Properties.Name -contains 'x-fog-permission') { $op.'x-fog-permission' } else { $null })
        }
        if ($class -ne 'system' -and -not $literalRoute) {
            if (-not $classOperations.ContainsKey($class)) {
                $classOperations[$class] = @{}
            }
            $classOperations[$class][$routeName] = $opId
        }
    }
}

# --- entity schemas -------------------------------------------------------

# Class -> field list, straight from the document. This is what makes typed
# parameters possible at all: property name, JSON type, the raw column name it
# maps to, length, enum values, whether the server sets it, whether it is
# required on create.

function Get-Key {
    # The value of one key of a schema, or null. Strict mode throws on a missing one.
    param($Object, [string]$Name)
    if ($null -ne $Object -and $Object.PSObject.Properties.Name -contains $Name) { return $Object.$Name }
    return $null
}

function Get-RequestFields {
    # The fields of the inline request body of an operation, name -> schema. Null
    # when the body is an object schema or there is no body.
    param([string]$Class, [string]$Route)
    if (-not ($classOperations.ContainsKey($Class) -and $classOperations[$Class].ContainsKey($Route))) { return $null }
    $record = $operations[$classOperations[$Class][$Route]]
    $operation = $oas.paths.($record.path).($record.method.ToLowerInvariant())
    $body = Get-Key (Get-Key (Get-Key (Get-Key $operation 'requestBody') 'content') 'application/json') 'schema'
    return (Get-Key $body 'properties')
}

# Ordered, and populated in sorted class order, because ConvertTo-Json emits a
# plain hashtable in whatever order it enumerates. That makes the output differ
# run to run, which turns the staleness test into a coin flip and every rebuild
# into an unreadable diff.
$schemaByClass = [ordered]@{}
foreach ($class in $snapshotClasses) {
    # The schema is named for the PHP short class (MACAddressAssociation, OS),
    # not ucfirst of the route class, so find it by a case-insensitive match
    # and use the name exactly as the snapshot spells it. Exactly one must match.
    $schemaMatches = @($oas.components.schemas.PSObject.Properties.Name | Where-Object { $_ -eq $class })
    if ($schemaMatches.Count -ne 1) {
        Add-Problem "class '$class' matches $($schemaMatches.Count) component schemas ($($schemaMatches -join ', ')); it needs exactly one"
        continue
    }
    $schemaName = $schemaMatches[0]
    $schema = $oas.components.schemas.$schemaName
    $required = @()
    if ($schema.PSObject.Properties.Name -contains 'required') { $required = @($schema.required) }
    # The schema of a model marks what a client cannot write. A hand-built class
    # (no x-fog-table, for example webhook) has a schema for the answer only, so
    # there the request bodies say what can be written, and their limits.
    $createFields = $null
    $updateFields = $null
    $handBuilt = $null -eq (Get-Key $schema 'x-fog-table')
    if ($handBuilt) {
        $createFields = Get-RequestFields -Class $class -Route 'create'
        $updateFields = Get-RequestFields -Class $class -Route 'update'
        if ($null -eq $createFields -and $null -eq $updateFields) {
            Add-Problem "class '$class' has no x-fog-table and no request body, so nothing says which fields can be written"
        }
        if ($classOperations[$class].ContainsKey('create')) {
            $createOp = $operations[$classOperations[$class]['create']]
            $required = @($oas.paths.($createOp.path).post.requestBody.content.'application/json'.schema.required)
        }
    }
    $fields = foreach ($prop in $schema.properties.PSObject.Properties) {
        $f = $prop.Value
        $onCreate = Get-Key $createFields $prop.Name
        $onUpdate = Get-Key $updateFields $prop.Name
        $readOnly = [bool](Get-Key $f 'readOnly')
        if ($handBuilt) {
            $readOnly = $null -eq $onCreate -and $null -eq $onUpdate
            if ($null -ne $onCreate) { $f = $onCreate } elseif ($null -ne $onUpdate) { $f = $onUpdate }
        }
        # OpenAPI 3.1 writes a nullable field as type [x, 'null'].
        $types = @(Get-Key $f 'type')
        $enumOf = if ($types -contains 'array') { Get-Key $f 'items' } else { $f }
        $enum = Get-Key $enumOf 'enum'
        [pscustomobject][ordered]@{
            name     = $prop.Name
            type     = $(if ($null -ne $types[0]) { @($types | Where-Object { $_ -ne 'null' })[0] } else { 'string' })
            column   = $(if ($f.PSObject.Properties.Name -contains 'x-fog-column') { $f.'x-fog-column' } else { $null })
            nullable = [bool]($types -contains 'null')
            readOnly = $readOnly
            updateOnly = [bool]($handBuilt -and $null -eq $onCreate -and $null -ne $onUpdate)
            sensitive = [bool](Get-Key $f 'x-fog-sensitive')
            maxLength = $(if ($f.PSObject.Properties.Name -contains 'maxLength') { $f.maxLength } else { $null })
            # A model constraint the column type does not carry -- host.name is
            # varchar(16) but Host::isHostnameSafe() allows 15 and a charset.
            # The emitter turns it into ValidatePattern, so a caller is told
            # before the request rather than by a 406 that names no field.
            pattern  = $(if ($f.PSObject.Properties.Name -contains 'pattern') { $f.pattern } else { $null })
            # The comma keeps a list of one value a list.
            enum     = $(if ($null -ne $enum) { , @($enum) } else { $null })
            required = ($required -contains $prop.Name)
            aliases  = @()
        }
    }
    $schemaByClass[$class] = [pscustomobject][ordered]@{
        schemaName = $schemaName
        table      = $(if ($schema.PSObject.Properties.Name -contains 'x-fog-table') { $schema.'x-fog-table' } else { $null })
        fields     = @($fields)
    }
}

# --- tiers ----------------------------------------------------------------

$tierOfClass = @{}
$tierDefs = @{}
foreach ($tierKey in Get-OverlayKeys $overlay.tiers) {
    $tier = $overlay.tiers.$tierKey
    if (-not ($tier.PSObject.Properties.Name -contains 'classes')) { continue }
    $tierDefs[$tierKey] = @($tier.operations)
    foreach ($class in $tier.classes) {
        if ($tierOfClass.ContainsKey($class)) {
            Add-Problem "class '$class' is in tier $($tierOfClass[$class]) and tier $tierKey; it must be in exactly one"
        }
        if ($snapshotClasses -notcontains $class) {
            Add-Problem "tier $tierKey lists class '$class', which the snapshot does not have. Either it was renamed upstream or it is a typo."
        }
        $tierOfClass[$class] = $tierKey
    }
}
foreach ($class in $snapshotClasses) {
    if (-not $tierOfClass.ContainsKey($class)) {
        Add-Problem "class '$class' exists in the snapshot but is in no tier. Every class needs a decision, even if the decision is 'read-only lookup'."
    }
}

# --- existing functions ---------------------------------------------------

$publicDir = Join-Path $ModuleRoot 'Public'
$existingFunctions = @{}
$existingAliases = @{}
if (Test-Path -LiteralPath $publicDir) {
    foreach ($file in (Get-ChildItem -LiteralPath $publicDir -Filter '*.ps1')) {
        $existingFunctions[$file.BaseName] = $true
        # Aliases count as claimed names too. A generated cmdlet cannot take a
        # name an alias already occupies -- Get-FogGroup is an alias for
        # Get-FogHostGroup today, and emitting a function by that name would
        # collide at import. Read from the AST rather than by line position, so
        # this sees an alias wherever it is legally declared.
        $parseErrors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile(
            $file.FullName, [ref]$null, [ref]$parseErrors)
        if ($parseErrors -and $parseErrors.Count -gt 0) { continue }
        foreach ($attr in $ast.FindAll({
                param($node) $node -is [System.Management.Automation.Language.AttributeAst] -and
                    $node.TypeName.Name -eq 'Alias' }, $true)) {
            if ($attr.Parent -isnot [System.Management.Automation.Language.ParamBlockAst]) { continue }
            foreach ($arg in $attr.PositionalArguments) {
                if ($arg -is [System.Management.Automation.Language.StringConstantExpressionAst]) {
                    $existingAliases[$arg.Value] = $file.BaseName
                }
            }
        }
    }
} else {
    Add-Problem "module Public directory not found at $publicDir"
}

$handWritten = @{}
foreach ($name in Get-OverlayKeys $overlay.handWritten) {
    $entry = $overlay.handWritten.$name
    if (-not $existingFunctions.ContainsKey($name)) {
        Add-Problem "overlay registers hand-written function '$name', but FogApi/Public/$name.ps1 does not exist"
    }
    $handWritten[$name] = $entry
}

$thinWrappers = @{}
foreach ($name in Get-OverlayKeys $overlay.thinWrappers) {
    $entry = $overlay.thinWrappers.$name
    if (-not $existingFunctions.ContainsKey($name)) {
        Add-Problem "overlay registers thin wrapper '$name', but FogApi/Public/$name.ps1 does not exist"
    }
    if (-not $operations.ContainsKey($entry.operation)) {
        Add-Problem "thin wrapper '$name' claims operation '$($entry.operation)', which is not in the snapshot"
    }
    $thinWrappers[$name] = $entry
}

# --- resolve the generated set -------------------------------------------

$folded = @{}
foreach ($rn in Get-OverlayKeys $overlay.naming.foldedOperations) {
    $folded[$rn] = $overlay.naming.foldedOperations.$rn
}
$opNaming = @{}
foreach ($rn in Get-OverlayKeys $overlay.naming.operations) {
    $opNaming[$rn] = $overlay.naming.operations.$rn
}

# Parameter aliases, resolved per class. Validated here rather than trusted:
# an alias that collides with a real parameter name silently shadows nothing and
# fails at import, and one naming a field the class does not have is a typo that
# would otherwise just never appear.
$paramAliasCommon = @{}
if ($overlay.PSObject.Properties.Name -contains 'parameterAliases') {
    foreach ($k in Get-OverlayKeys $overlay.parameterAliases.common) {
        $paramAliasCommon[$k] = @($overlay.parameterAliases.common.$k)
    }
    foreach ($cls in Get-OverlayKeys $overlay.parameterAliases.byClass) {
        if ($snapshotClasses -notcontains $cls) {
            Add-Problem "parameterAliases.byClass names class '$cls', which the snapshot does not have"
            continue
        }
        $fieldNames = @($schemaByClass[$cls].fields | ForEach-Object { $_.name })
        foreach ($field in Get-OverlayKeys $overlay.parameterAliases.byClass.$cls) {
            if ($fieldNames -notcontains $field) {
                Add-Problem "parameterAliases.byClass.$cls names field '$field', which is not a field of that class"
                continue
            }
            foreach ($alias in @($overlay.parameterAliases.byClass.$cls.$field)) {
                if ($fieldNames -contains $alias) {
                    Add-Problem "parameterAliases.byClass.$cls.$field aliases '$alias', which is already a real field on that class"
                }
            }
        }
    }
}

function Resolve-ParameterAliases {
    <#
    Every alias for one parameter of one class: the common ones plus that
    class's own, deduplicated and in a stable order so the spec stays
    byte-identical between runs.
    #>
    param([string]$Class, [string]$Parameter)
    $all = [System.Collections.Generic.List[string]]::new()
    if ($paramAliasCommon.ContainsKey($Parameter)) {
        foreach ($a in $paramAliasCommon[$Parameter]) { $all.Add($a) }
    }
    $byClass = $overlay.parameterAliases.byClass
    if ($byClass -and ($byClass.PSObject.Properties.Name -contains $Class)) {
        $forClass = $byClass.$Class
        if ($forClass.PSObject.Properties.Name -contains $Parameter) {
            foreach ($a in @($forClass.$Parameter)) { $all.Add($a) }
        }
    }
    @($all | Select-Object -Unique)
}

$fifteenAbsentOps = @($overlay.fifteen.absentOperations)
$fifteenAbsentClasses = @($overlay.fifteen.absentClasses.classes)
$fifteenSpellings = @{}
foreach ($rn in Get-OverlayKeys $overlay.fifteen.routeSpellings) {
    $fifteenSpellings[$rn] = $overlay.fifteen.routeSpellings.$rn
}

# operation -> which L1 wrapper carries it
$l1For = @{
    list   = 'Get-FogObject'
    indiv  = 'Get-FogObject'
    active = 'Get-FogObject'
    search = 'Find-FogObject'
    create = 'New-FogObject'
    update = 'Update-FogObject'
    delete = 'Remove-FogObject'
    task   = 'New-FogObject'
    cancel = 'Remove-FogObject'
}

# Filled after the alias tables are built, because validating an alias needs the
# field list the schema pass produces.
foreach ($class in $snapshotClasses) {
    if (-not $schemaByClass.Contains($class)) { continue }
    foreach ($field in $schemaByClass[$class].fields) {
        $field.aliases = @(Resolve-ParameterAliases -Class $class -Parameter $field.name)
    }
}

$generated = [System.Collections.Generic.List[object]]::new()
# Seeded from the overlay, not from the files in Public. A name is "taken" only
# when a human owns it; seeding from disk would make the emitter's own output
# from a previous run look like a hand-written claim and skip regenerating it,
# which quietly freezes every generated cmdlet after its first emit.
$claimedNames = @{}
foreach ($name in $handWritten.Keys) { $claimedNames[$name] = 'hand-written' }
foreach ($name in $thinWrappers.Keys) { $claimedNames[$name] = 'thin-wrapper' }
# An alias occupies a name as surely as a function does.
foreach ($name in $existingAliases.Keys) {
    if (-not $claimedNames.ContainsKey($name)) { $claimedNames[$name] = 'alias' }
}

$thinWrapperOps = @{}
foreach ($name in $thinWrappers.Keys) { $thinWrapperOps[$thinWrappers[$name].operation] = $name }

foreach ($class in $snapshotClasses) {
    $tierKey = $tierOfClass[$class]
    # A class in no tier has no key. Add-Problem already recorded it in the tier block, so skip it and let the problem list print.
    if ($null -eq $tierKey -or -not $tierDefs.ContainsKey($tierKey)) { continue }
    # No operationId had the form Group_Action with this class as the group, so
    # the index loop recorded nothing for it. Say so by name rather than
    # dereference null.
    if (-not $classOperations.ContainsKey($class)) {
        Add-Problem "class '$class' has no operation whose operationId is Group_Action with a generic action, so no generic route could be resolved for it. The snapshot's operationId format may not match what this builder expects."
        continue
    }
    $wanted = $tierDefs[$tierKey]
    foreach ($routeName in $wanted) {
        if (-not $classOperations[$class].ContainsKey($routeName)) {
            # Not an error: tier 1 asks for task/cancel/active, and only the
            # eight tasking classes have them.
            continue
        }
        # An operation that merges into another names no function of its own.
        # 'list' merges into 'indiv' because Get-Fog{Noun} answers both -- no
        # arguments returns everything, -id or -name narrows to one -- so the
        # list operation is recorded on that function rather than beside it.
        if ($opNaming[$routeName].PSObject.Properties.Name -contains 'mergesInto') {
            continue
        }
        $opId = $classOperations[$class][$routeName]
        $naming = $opNaming[$routeName]
        if ($null -eq $naming) {
            Add-Problem "no naming rule for route '$routeName' (needed by $opId)"
            continue
        }
        if (-not $approvedVerbs.ContainsKey($naming.verb)) {
            Add-Problem "verb '$($naming.verb)' for route '$routeName' is not an approved PowerShell verb"
            continue
        }
        $noun = if ($naming.nounForm -eq 'plural') { Resolve-PluralNoun $class } else { Resolve-Noun $class }
        $infix = if ($naming.PSObject.Properties.Name -contains 'infix') { $naming.infix } else { '' }
        $suffix = if ($naming.PSObject.Properties.Name -contains 'suffix') { $naming.suffix } else { '' }
        $fn = New-FunctionName -Verb $naming.verb -Noun $noun -Infix $infix -Suffix $suffix

        # Operations that merge into this one, so the emitter knows which
        # parameter sets to build and the coverage matrix can score them as
        # covered rather than missing.
        $mergedOps = @()
        foreach ($otherRoute in $opNaming.Keys) {
            $otherNaming = $opNaming[$otherRoute]
            if ($otherNaming.PSObject.Properties.Name -notcontains 'mergesInto') { continue }
            if ($otherNaming.mergesInto -ne $routeName) { continue }
            if (-not $classOperations[$class].ContainsKey($otherRoute)) { continue }
            $mergedOps += $classOperations[$class][$otherRoute]
        }

        $status = 'generate'
        $aliases = @()
        $replaces = $null
        $blockedBy = $null
        # The plural spelling this function replaces. Kept as an alias so
        # Get-FogHosts and its siblings keep working; it is not the function
        # name any more.
        if ($naming.PSObject.Properties.Name -contains 'pluralAlias' -and $naming.pluralAlias) {
            $pluralName = New-FunctionName -Verb $naming.verb -Noun (Resolve-PluralNoun $class) -Infix $infix -Suffix $suffix
            if ($pluralName -ne $fn) { $aliases += $pluralName }
        }
        $wrapperOpId = $opId
        if (-not $thinWrapperOps.ContainsKey($wrapperOpId)) {
            # A merged operation can be the one an existing wrapper covers:
            # Get-FogHosts stands in for Host_List, which now belongs to
            # Get-FogHost rather than to a function of its own.
            foreach ($m in $mergedOps) {
                if ($thinWrapperOps.ContainsKey($m)) { $wrapperOpId = $m; break }
            }
        }
        if ($claimedNames[$fn] -eq 'alias') {
            # Skipped rather than emitted: the name belongs to an alias of some
            # other function, so emitting it would collide at import. Freeing
            # the name is a decision for whoever owns that alias.
            $status = 'skipped-name-taken'
            $blockedBy = $existingAliases[$fn]
        } elseif ($claimedNames[$fn] -eq 'hand-written') {
            # A hand-written function owns this name, so it wins outright --
            # checked BEFORE the thin-wrapper branch, because a merged operation
            # can match a wrapper while the merged NAME belongs to something
            # hand-written. Get-FogHost is the case: it identifies the local
            # machine when given nothing, Get-FogHosts is a thin wrapper for
            # Host_List, and without this order the generated Get-FogHost would
            # claim to replace the wrapper and quietly displace the hand-written
            # local-machine behaviour.
            $status = 'skipped-name-taken'
        } elseif ($thinWrapperOps.ContainsKey($wrapperOpId)) {
            # An existing wrapper already covers this operation. The generated
            # name wins where they differ and the old name becomes an alias;
            # nothing is deleted, so no caller breaks.
            $replaces = $thinWrapperOps[$wrapperOpId]
            if ($replaces -ne $fn) { $aliases = @($replaces) }
            $status = 'replaces-thin-wrapper'
        } elseif ($claimedNames.ContainsKey($fn)) {
            # A hand-written function already owns this name. Skip rather than
            # collide -- Get-FogHost is the standing example: it identifies the
            # local machine when given nothing, which no generated cmdlet does.
            $status = 'skipped-name-taken'
        }

        $op = $operations[$opId]
        $onFifteen = -not ($fifteenAbsentOps -contains $routeName -or $fifteenAbsentClasses -contains $class)
        $fifteenPath = $null
        if ($onFifteen -and $fifteenSpellings.ContainsKey($routeName)) {
            $fifteenPath = $fifteenSpellings[$routeName]
        }

        $generated.Add([pscustomobject]@{
            functionName  = $fn
            status        = $status
            blockedBy     = $blockedBy
            replaces      = $replaces
            aliases       = $aliases
            suppressedAliases = @()
            verb          = $naming.verb
            noun          = "$infix$($overlay.naming.prefix)$noun$suffix"
            operationId   = $opId
            routeName     = $routeName
            mergedOperations = @($mergedOps)
            class         = $class
            tier          = $tierKey
            method        = $op.method
            path          = $op.path
            permission    = $op.permission
            summary       = $op.summary
            l1Function    = $(if ($l1For.ContainsKey($routeName)) { $l1For[$routeName] } else { $null })
            canonicalPathOnly = ($canonicalPathsOnly -contains $class)
            # A route of its own has rules that the generic help cannot know.
            description   = $(if ($canonicalPathsOnly -contains $class) { $op.description } else { $null })
            foldedRoutes  = @(Get-OverlayKeys $overlay.naming.foldedOperations | Where-Object { $classOperations[$class].ContainsKey($_) })
            coreObject    = $class
            schema        = $(if ($schemaByClass.Contains($class)) { $schemaByClass[$class].schemaName } else { $null })
            onFogFifteen  = $onFifteen
            fifteenPath   = $fifteenPath
        })
        if ($status -eq 'generate' -or $status -eq 'replaces-thin-wrapper') {
            if ($claimedNames.ContainsKey($fn) -and $status -eq 'generate') {
                Add-Problem "generated name collision on '$fn' (from $opId)"
            }
            $claimedNames[$fn] = $opId
        }
    }
}

# --- tier 5 fixed routes -------------------------------------------------

$fixed = [System.Collections.Generic.List[object]]::new()
foreach ($routeName in Get-OverlayKeys $overlay.tiers.'5'.operations) {
    $entry = $overlay.tiers.'5'.operations.$routeName
    $fixedOpId = $fixedRouteOpId[$routeName]
    if ($null -eq $fixedOpId -or -not $operations.ContainsKey($fixedOpId)) {
        Add-Problem "tier 5 lists route '$routeName', which is not an operationId in the snapshot"
        continue
    }
    $op = $operations[$fixedOpId]
    $verb = $entry.function.Split('-')[0]
    if (-not $approvedVerbs.ContainsKey($verb)) {
        Add-Problem "tier 5 function '$($entry.function)' uses unapproved verb '$verb'"
    }
    $fixed.Add([pscustomobject]@{
        functionName = $entry.function
        operationId  = $fixedOpId
        method       = $op.method
        path         = $op.path
        permission   = $op.permission
        summary      = $op.summary
        tier         = '5'
        existing     = $(if ($entry.PSObject.Properties.Name -contains 'existing') { $entry.existing } else { $null })
        note         = $(if ($entry.PSObject.Properties.Name -contains 'note') { $entry.note } else { $null })
        # Fixed routes have no L1 representation, which is the one sanctioned
        # reason to call the transport directly.
        l1Function   = $null
    })
}

# --- an alias must never shadow a generated function ---------------------

# A thin wrapper's old name becomes an alias on whatever replaced it, which is
# how callers keep working. That is wrong when the same name is ALSO a generated
# function: Get-FogSetting was the search wrapper's name, so Find-FogSetting
# claimed it as an alias -- and shadowed the real generated Get-FogSetting,
# which then answered as a search and refused -settingName. The alias wins at
# resolution time, so the collision is silent until something calls it.
$generatedNameSet = @{}
foreach ($fn in $generated) {
    if ($fn.status -in @('generate', 'replaces-thin-wrapper')) { $generatedNameSet[$fn.functionName] = $true }
}
# The same holds for a hand-written function or a thin wrapper. Both must exist
# as files in Public (checked above), so an alias with that name always collides
# with a real function. Nine such pairs reached dev: Get-FogImage claimed
# Get-FogImages while the hand-written Get-FogImages was still exported. The
# alias wins at call time, so Set-FogSetting ran Update-FogSetting and refused
# its own -settingName, and PlatyPS stopped the release build because
# Get-Command returned two commands for one name. Which of each pair should
# survive is recorded in FogApi's docs/adr/0001-thin-wrappers-and-generated-cmdlets.md.
foreach ($name in $handWritten.Keys) { $generatedNameSet[$name] = $true }
foreach ($name in $thinWrappers.Keys) { $generatedNameSet[$name] = $true }
foreach ($fn in $generated) {
    if (-not $fn.aliases -or $fn.aliases.Count -eq 0) { continue }
    $kept = @()
    foreach ($alias in $fn.aliases) {
        if ($generatedNameSet.ContainsKey($alias) -and $alias -ne $fn.functionName) {
            # Dropped, not an error: the function of that name is the better
            # answer for a caller typing it, and it is emitted either way.
            $fn.suppressedAliases = @($fn.suppressedAliases) + $alias
            continue
        }
        $kept += $alias
    }
    $fn.aliases = @($kept)
}

# --- every file in Public is accounted for -------------------------------

# Checked here rather than alongside the overlay reads, because a file the
# emitter produced is accounted for by the spec itself and needs no overlay
# entry. Running this before the generated set was resolved flagged every
# emitted file as unclassified.
$generatedNames = @{}
foreach ($fn in $generated) { $generatedNames[$fn.functionName] = $true }
foreach ($fx in $fixed) { $generatedNames[$fx.functionName] = $true }
foreach ($name in $existingFunctions.Keys) {
    if ($handWritten.ContainsKey($name)) { continue }
    if ($thinWrappers.ContainsKey($name)) { continue }
    if ($generatedNames.ContainsKey($name)) { continue }
    Add-Problem "FogApi/Public/$name.ps1 exists but nothing accounts for it: it is not in the overlay's handWritten or thinWrappers, and the spec does not generate a function by that name. Classify it in the overlay, or delete it if the emitter no longer produces it."
}

# --- report --------------------------------------------------------------

if ($script:Problems.Count -gt 0) {
    Write-Host ''
    Write-Host "Build-FogApiSpec found $($script:Problems.Count) problem(s):" -ForegroundColor Red
    $script:Problems | Sort-Object -Unique | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host ''
    throw "spec not written: $($script:Problems.Count) problem(s) above"
}

$toGenerate = @($generated | Where-Object { $_.status -in @('generate', 'replaces-thin-wrapper') })

# fogproject ADR 0050 made info.version the API contract version (1.0.0) and
# moved the FOG release to info.x-fog-version. A document from an older
# server has only info.version, which is the release there.
# Strict mode (line 70) throws on a missing property, so test for it by name.
# Invoke-FogApiGeneration.ps1 applies the same rule to documentVersion.
$fogRelease = if ($oas.info.PSObject.Properties['x-fog-version']) { $oas.info.'x-fog-version' } else { $oas.info.version }

$spec = [ordered]@{
    '$comment'   = @(
        'GENERATED FILE. Do not edit.',
        'Rebuild with spec/tools/Build-FogApiSpec.ps1 after changing either input.',
        'Inputs: spec/openapi/fog-v1.json (regenerated from fogproject) and',
        'spec/overlay/fog-api-overlay.json (hand-maintained decisions).',
        'Every emitter -- PowerShell, Python, bash -- reads this file and nothing else.'
    )
    specVersion  = 1
    source       = [ordered]@{
        openapi     = 'spec/openapi/fog-v1.json'
        fogVersion  = $fogRelease
        overlay     = 'spec/overlay/fog-api-overlay.json'
        oasVersion  = $oas.openapi
    }
    paging       = $oas.'x-fog-paging'
    security     = [ordered]@{
        headers = @('fog-api-token', 'fog-user-token')
        note    = 'Both tokens are already base64 as issued by the web UI. Send them verbatim; encoding them again double-encodes and 401s every call.'
        unauthenticatedRoutes = @('/system/status', '/system/info', '/system/openapi', '/swagger.json')
    }
    fifteen      = $overlay.fifteen
    stats        = [ordered]@{
        snapshotClasses    = $snapshotClasses.Count
        snapshotOperations = $operations.Count
        tieredClasses      = $tierOfClass.Count
        candidateOps       = $generated.Count
        toGenerate         = $toGenerate.Count
        skippedNameTaken   = @($generated | Where-Object { $_.status -eq 'skipped-name-taken' }).Count
        replacesThinWrapper = @($generated | Where-Object { $_.status -eq 'replaces-thin-wrapper' }).Count
        fixedRoutes        = $fixed.Count
        handWritten        = $handWritten.Count
    }
    functions    = @($generated)
    fixedRoutes  = @($fixed)
    handWritten  = $overlay.handWritten
    thinWrappers = $overlay.thinWrappers
    schemas      = $schemaByClass
    folded       = $overlay.naming.foldedOperations
    parameterAliases = $overlay.parameterAliases
    retiredClasses = @($overlay.retiredClasses.classes)
}

$json = $spec | ConvertTo-Json -Depth 12
Set-Content -LiteralPath $OutFile -Value $json -Encoding utf8

Write-Host "wrote $OutFile"
Write-Host ("  snapshot: {0} classes, {1} operations" -f $spec.stats.snapshotClasses, $spec.stats.snapshotOperations)
Write-Host ("  generated: {0} functions ({1} replace a thin wrapper, {2} skipped because a hand-written function owns the name)" -f `
    $spec.stats.toGenerate, $spec.stats.replacesThinWrapper, $spec.stats.skippedNameTaken)
Write-Host ("  hand-written: {0}   fixed routes: {1}" -f $spec.stats.handWritten, $spec.stats.fixedRoutes)

if ($PassThru) { [pscustomobject]$spec }
