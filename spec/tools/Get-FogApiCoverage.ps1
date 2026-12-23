#Requires -Version 5.1
<#
.SYNOPSIS
Writes docs/ApiCoverage.md: every operation FOG serves, and what FogApi offers
for it.

.DESCRIPTION
The point of this report is the denominator. "66 public functions" says nothing
about coverage; "FOG 1.6 serves 554 operations across 52 classes" turns coverage
into a number that can go up.

Five states per operation, and the distinction between the last three is the
one that matters:

  covered       a typed cmdlet exists today (hand-written or a thin wrapper)
  planned       the spec says a cmdlet will be generated for it
  folded        deliberately a parameter on another cmdlet rather than its own
                cmdlet -- count, names and ids on the list cmdlet
  deferred      understood, deliberately not modelled yet, and the overlay says
                why. 'join' is here: it was folded onto a create -Upsert switch
                until a live server showed the document had it wrong.
  L1-only       reachable only as Get-FogObject -type object -coreObject <x>.
                Not a bug and not necessarily a gap: nobody wants a typed
                cmdlet for every write verb on every lookup table. It is the
                honest residual, and it is what the tiers are chosen against.

Deferred is kept separate from folded on purpose. Folded means "handled, just
not as its own cmdlet"; deferred means "not handled". Collapsing the two would
let the report claim coverage that does not exist, which is the one thing it
must never do.

Reads spec/fog-api-spec.json, so it reports what the spec actually resolved to
rather than what anyone intended, and spec/openapi/fog-v1.json for the
denominator -- which operations the server declares at all. The resolved spec
alone cannot supply that: it lists what FogApi models, so an operation missing
from it may be absent upstream or merely un-modelled, and a report that renders
those the same would claim L1 reachability that does not exist.

.PARAMETER SpecFile
Path to the resolved spec. Defaults to spec/fog-api-spec.json.

.PARAMETER OutFile
Where to write the report. Defaults to docs/ApiCoverage.md.

.EXAMPLE
./spec/tools/Get-FogApiCoverage.ps1

Regenerates docs/ApiCoverage.md.
#>
[CmdletBinding()]
param (
    [string]$SpecFile,
    [string]$OutFile
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$specRoot = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$repoRoot = Split-Path -Parent $specRoot
if (-not $SpecFile) { $SpecFile = Join-Path $specRoot 'fog-api-spec.json' }
if (-not $OutFile)  { $OutFile  = Join-Path (Join-Path $repoRoot 'docs') 'ApiCoverage.md' }

if (-not (Test-Path -LiteralPath $SpecFile)) {
    throw "Spec not found at $SpecFile. Run spec/tools/Build-FogApiSpec.ps1 first."
}
$spec = Get-Content -LiteralPath $SpecFile -Raw | ConvertFrom-Json

# What the server actually serves, taken from the snapshot the spec was built
# from. The resolved spec records only the operations FogApi models, so it
# cannot distinguish an operation that is absent upstream from one that is
# merely un-modelled -- and those two must not render the same. '-' claims the
# operation is reachable through the generic L1 wrappers, and Get-FogObject
# cannot reach a route the server does not serve.
#
# This matters as of 1.6.0-beta.3860: 20 classes no longer declare search and
# history/tasklog no longer declare the write verbs, so assuming every generic
# route is served would print '-' for 28 operations that answer 501 or an
# empty envelope.
$snapshotFile = Join-Path (Join-Path $specRoot 'openapi') 'fog-v1.json'
if (-not (Test-Path -LiteralPath $snapshotFile)) {
    throw "Snapshot not found at $snapshotFile."
}
$snapshot = Get-Content -LiteralPath $snapshotFile -Raw | ConvertFrom-Json
$httpMethods = @('get', 'post', 'put', 'patch', 'delete')

# Route name -> the action half of FOG's operationId. A copy of the generic
# shapes in $actionToRoute in Build-FogApiSpec.ps1, kept here so this script
# runs on its own. It holds the thirteen routes the matrix scores, so it leaves
# out classexport and classimport, which the matrix does not count.
$routeToAction = @{
    list = 'List'; indiv = 'Get'; create = 'Create'; update = 'Update'; delete = 'Delete'
    search = 'Search'; count = 'Count'; names = 'ListName'; ids = 'ListId'; join = 'Join'
    task = 'CreateTask'; cancel = 'CancelTask'; active = 'ListActive'
}

$servedOps = @{}
$groupOf = @{}
foreach ($path in $snapshot.paths.PSObject.Properties) {
    foreach ($method in $path.Value.PSObject.Properties) {
        if ($method.Name -notin $httpMethods) { continue }
        $id = $method.Value.operationId
        if ($id) { $servedOps[$id] = $true }
        # FOG's operationId is Group_Action, and the group is the PHP short class
        # name (MACAddressAssociation), not ucfirst of the tag. Learn it from the
        # document: the group of a generic operation whose lowercase form is the
        # operation's tag. Only a generic action counts, because a literal route
        # can spell its group differently (Storagegroup_UploadSnapinFile beside
        # StorageGroup_List).
        $tag = @($method.Value.tags)[0]
        $parts = $id -split '_', 2
        if ($tag -and $parts.Count -eq 2 -and $parts[0].ToLowerInvariant() -eq $tag -and
            $routeToAction.ContainsValue($parts[1])) {
            $groupOf[$tag] = $parts[0]
        }
    }
}

# Only an entry that actually folds somewhere counts as folded. An entry with a
# null foldsInto is one the overlay deliberately deferred -- 'join' is there
# because the document's description of it turned out to be wrong -- and
# reporting a deferred operation as folded would claim coverage that does not
# exist, which is the one thing this report must not do.
$foldedRoutes = @(
    $spec.folded.PSObject.Properties |
        Where-Object { $_.Name -notlike '$*' -and $_.Value.foldsInto } |
        ForEach-Object { $_.Name }
)
$deferredRoutes = @(
    $spec.folded.PSObject.Properties |
        Where-Object { $_.Name -notlike '$*' -and -not $_.Value.foldsInto } |
        ForEach-Object { $_.Name }
)

# A command exists when its file is in Public. The spec alone cannot tell: it
# says 'generate' before and after the emitter runs.
$publicDir = Join-Path (Join-Path $repoRoot 'FogApi') 'Public'
function Get-CommandState {
    param([string]$Name)
    if (Test-Path -LiteralPath (Join-Path $publicDir "$Name.ps1")) { 'covered' } else { 'planned' }
}

# operationId -> the function that answers for it
$answeredBy = @{}
foreach ($fn in $spec.functions) {
    # An operation this function absorbed is answered by it, so it is covered by
    # whatever this function's own state is. Get-FogPrinter takes both indiv and
    # list; scoring list as L1-only because it has no record of its own would
    # under-report by one row per class.
    foreach ($merged in @($fn.mergedOperations)) {
        $mergedState = if ($fn.status -eq 'generate') { Get-CommandState $fn.functionName } else { 'covered' }
        $answeredBy[$merged] = [pscustomobject]@{ name = $fn.functionName; state = $mergedState }
    }
    if ($fn.status -eq 'skipped-name-taken') {
        # A hand-written function owns the name, which means it also owns the
        # operation -- Get-FogHost over host/indiv, for instance.
        $answeredBy[$fn.operationId] = [pscustomobject]@{ name = $fn.functionName; state = 'covered' }
    } elseif ($fn.status -eq 'replaces-thin-wrapper') {
        $answeredBy[$fn.operationId] = [pscustomobject]@{ name = "$($fn.replaces) -> $($fn.functionName)"; state = 'covered' }
    } else {
        $answeredBy[$fn.operationId] = [pscustomobject]@{ name = $fn.functionName; state = (Get-CommandState $fn.functionName) }
    }
}
foreach ($fx in $spec.fixedRoutes) {
    $state = if ($fx.existing) { 'covered' } else { Get-CommandState $fx.functionName }
    $name = if ($fx.existing -and $fx.existing -ne $fx.functionName) { "$($fx.existing) -> $($fx.functionName)" } else { $fx.functionName }
    $answeredBy[$fx.operationId] = [pscustomobject]@{ name = $name; state = $state }
}

# Rebuild the full operation list from the schemas plus the spec's own class
# view. Everything not answered above is folded or L1-only.
$classes = @($spec.schemas.PSObject.Properties.Name | Sort-Object)
$genericRoutes = @('list', 'indiv', 'create', 'update', 'delete', 'search', 'count', 'names', 'ids', 'join', 'task', 'cancel', 'active')

$tierOf = @{}
foreach ($fn in $spec.functions) { $tierOf[$fn.class] = $fn.tier }

$rows = [System.Collections.Generic.List[object]]::new()
$totals = @{ covered = 0; planned = 0; folded = 0; l1 = 0; deferred = 0 }

foreach ($class in $classes) {
    $classFns = @($spec.functions | Where-Object { $_.class -eq $class })
    $known = @{}
    foreach ($fn in $classFns) { $known[$fn.routeName] = $fn }

    $cells = [ordered]@{}
    foreach ($route in $genericRoutes) {
        # Only score routes the server actually serves for this class, and let
        # the snapshot say so rather than guessing per route name. Every
        # generic operation is named {Group}_{Action} in FOG's own document,
        # which is the same id built above; the fixed routes are the only ones
        # that break the convention and they are scored from $spec.fixedRoutes.
        $opId = if ($groupOf.ContainsKey($class)) { $groupOf[$class] + '_' + $routeToAction[$route] } else { '' }
        $served = $opId -ne '' -and $servedOps.ContainsKey($opId)

        if (-not $served) { $cells[$route] = ''; continue }

        if ($answeredBy.ContainsKey($opId)) {
            $a = $answeredBy[$opId]
            $cells[$route] = if ($a.state -eq 'covered') { 'x' } else { 'o' }
            $totals[$a.state] += 1
        } elseif ($foldedRoutes -contains $route) {
            $cells[$route] = 'f'
            $totals.folded += 1
        } elseif ($deferredRoutes -contains $route) {
            $cells[$route] = 'd'
            $totals.deferred += 1
        } else {
            $cells[$route] = '-'
            $totals.l1 += 1
        }
    }
    $rows.Add([pscustomobject]@{ class = $class; tier = $(if ($tierOf.ContainsKey($class)) { $tierOf[$class] } else { '?' }); cells = $cells })
}

$sb = [System.Text.StringBuilder]::new()
$null = $sb.AppendLine('# API coverage')
$null = $sb.AppendLine()
$null = $sb.AppendLine('<!-- GENERATED by spec/tools/Get-FogApiCoverage.ps1. Do not edit. -->')
$null = $sb.AppendLine()
$null = $sb.AppendLine(("FOG {0} serves **{1} operations** across **{2} route classes**. This is what FogApi offers for each of them." -f `
    $spec.source.fogVersion, $spec.stats.snapshotOperations, $spec.stats.snapshotClasses))
$null = $sb.AppendLine()
$null = $sb.AppendLine('Generated from `spec/fog-api-spec.json`, which is itself built from FOG''s own OpenAPI document. Rebuild with `spec/tools/Build-FogApiSpec.ps1` then this script.')
$null = $sb.AppendLine()
$null = $sb.AppendLine('| Key | Meaning |')
$null = $sb.AppendLine('|---|---|')
$null = $sb.AppendLine('| `x` | A typed cmdlet exists today. |')
$null = $sb.AppendLine('| `o` | A typed cmdlet is specified, but FogApi does not have it yet. |')
$null = $sb.AppendLine('| `f` | Folded: a parameter on another cmdlet rather than a cmdlet of its own. |')
$null = $sb.AppendLine('| `d` | Deferred: the operation is understood but deliberately not modelled yet. See `folded` in the spec for why. |')
$null = $sb.AppendLine('| `-` | Reachable only through the generic L1 wrappers. |')
$null = $sb.AppendLine('| (blank) | The server does not serve this operation for this class. |')
$null = $sb.AppendLine()
$null = $sb.AppendLine(('**Totals:** {0} covered, {1} specified, {2} folded, {3} deferred, {4} L1-only.' -f `
    $totals.covered, $totals.planned, $totals.folded, $totals.deferred, $totals.l1))
$null = $sb.AppendLine()
$null = $sb.AppendLine('## Per-class operations')
$null = $sb.AppendLine()
$null = $sb.AppendLine('| Class | Tier | ' + (($genericRoutes | ForEach-Object { '`' + $_ + '`' }) -join ' | ') + ' |')
$null = $sb.AppendLine('|---|---|' + (($genericRoutes | ForEach-Object { '---' }) -join '|') + '|')
foreach ($row in $rows) {
    $cellText = @($genericRoutes | ForEach-Object { $row.cells[$_] })
    $null = $sb.AppendLine(('| `{0}` | {1} | {2} |' -f $row.class, $row.tier, ($cellText -join ' | ')))
}

$null = $sb.AppendLine()
$null = $sb.AppendLine('## Fixed routes')
$null = $sb.AppendLine()
$null = $sb.AppendLine('Endpoints with no class shape, so no L1 representation. These are the only cmdlets allowed to call `Invoke-FogApi` directly.')
$null = $sb.AppendLine()
$null = $sb.AppendLine('| Operation | Method | Path | Cmdlet | State | Note |')
$null = $sb.AppendLine('|---|---|---|---|---|---|')
foreach ($fx in ($spec.fixedRoutes | Sort-Object operationId)) {
    $state = if ($answeredBy[$fx.operationId].state -eq 'covered') { 'covered' } else { 'specified' }
    $existing = if ($fx.existing -and $fx.existing -ne $fx.functionName) { "was ``$($fx.existing)``. " } else { '' }
    $note = ($existing + $(if ($fx.note) { $fx.note } else { '' })).Trim()
    $null = $sb.AppendLine(('| `{0}` | {1} | `{2}` | `{3}` | {4} | {5} |' -f `
        $fx.operationId, $fx.method, $fx.path, $fx.functionName, $state, $note))
}

$null = $sb.AppendLine()
$null = $sb.AppendLine('## Hand-written functions')
$null = $sb.AppendLine()
$null = $sb.AppendLine('Registered rather than generated, so they read as covered rather than as gaps, and so the Python and bash emitters know which ones they owe. `workflow` functions carry version branching, join-table reconciliation or multi-call orchestration; generating those would mean generating judgement.')
$null = $sb.AppendLine()
$null = $sb.AppendLine('| Function | Category | Platform | Ports owed | Note |')
$null = $sb.AppendLine('|---|---|---|---|---|')
foreach ($name in (@($spec.handWritten.PSObject.Properties.Name | Where-Object { $_ -notlike '$*' }) | Sort-Object)) {
    $e = $spec.handWritten.$name
    $targets = if ($e.targets.Count -gt 0) { ($e.targets -join ', ') } else { 'none' }
    $note = if ($e.PSObject.Properties.Name -contains 'note') { $e.note } else { '' }
    $null = $sb.AppendLine(('| `{0}` | {1} | {2} | {3} | {4} |' -f $name, $e.category, $e.platform, $targets, $note))
}

$null = $sb.AppendLine()
$null = $sb.AppendLine('## FOG 1.5')
$null = $sb.AppendLine()
$null = $sb.AppendLine('No spec exists for the 1.5 line: it ships no `commons/schema-expected.php`, so nothing describes its types. The deltas below are hand-recorded in `spec/overlay/fog-api-overlay.json` and are what every generated cmdlet branches on.')
$null = $sb.AppendLine()
$null = $sb.AppendLine(('- **Envelope:** {0}' -f $spec.fifteen.envelope))
$null = $sb.AppendLine(('- **Paging:** {0}' -f $spec.fifteen.paging))
$null = $sb.AppendLine(('- **Operations 1.5 does not have:** {0}' -f (($spec.fifteen.absentOperations | ForEach-Object { '`' + $_ + '`' }) -join ', ')))
$null = $sb.AppendLine(('- **Classes 1.5 does not have:** {0}' -f (($spec.fifteen.absentClasses.classes | ForEach-Object { '`' + $_ + '`' }) -join ', ')))

$dir = Split-Path -Parent $OutFile
if (-not (Test-Path -LiteralPath $dir)) { $null = New-Item -ItemType Directory -Path $dir -Force }
Set-Content -LiteralPath $OutFile -Value $sb.ToString() -Encoding utf8

Write-Host "wrote $OutFile"
Write-Host ("  {0} covered, {1} specified, {2} folded, {3} deferred, {4} L1-only" -f $totals.covered, $totals.planned, $totals.folded, $totals.deferred, $totals.l1)
