# ADR 0001: Thin wrappers and the generated cmdlets that replace them

- **Status:** Accepted for 2612.11.x. The long-term direction is open (see [Next decision](#next-decision)).
- **Date:** 2026-12-09
- **Related:** #65 (generated cmdlets), #63 (Get-FogGroup alias rename), #82 (release that failed), `CONTEXT-api-coverage-plan.md` ("Locked decisions")

## Context

FogApi has hand-written "thin wrappers": short functions with plural names that read one class
through `Get-FogObject`, for example `Get-FogImages` and `Get-FogSnapins`. The spec overlay lists
them under `thinWrappers`.

#65 generated a cmdlet family for every class from FOG 1.6's OpenAPI document. For eight of the
wrapper classes this gave a singular getter for the same route, for example `Get-FogImage`.
`Update-FogSetting` also covers the same route as the hand-written `Set-FogSetting`.

The plan's locked decision was: *"Better name becomes the function, old name becomes an alias."*
That was done halfway. Each generated cmdlet took the old name as an alias, but the wrapper's file
was not deleted, so the old name was both a function and an alias. In PowerShell an alias wins
over a function, so:

- every old name ran the generated cmdlet, not the wrapper;
- `Set-FogSetting -settingName X -value Y` failed, because `Update-FogSetting` has no
  `-settingName`;
- PlatyPS stopped the 2607.10.x release build (#82), because `Get-Command` returned two commands
  for one name.

## Decision (for 2612.11.x)

Both forms ship, and each name means one command:

| Old name (hand-written, unchanged from 2607.10.1) | New name (generated) |
|---|---|
| `Get-FogImages` | `Get-FogImage` |
| `Get-FogSnapins` | `Get-FogSnapin` |
| `Get-FogModules` | `Get-FogModule` |
| `Get-FogSettings` | `Get-FogSetting` |
| `Get-FogScheduledTasks` | `Get-FogScheduledTask` |
| `Get-FogMacAddresses` | `Get-FogMacAddressAssociation` |
| `Get-FogGroupAssociations` | `Get-FogGroupAssociation` |
| `Get-FogSnapinAssociations` | `Get-FogSnapinAssociation` |
| `Set-FogSetting` | `Update-FogSetting` |

Two rules enforce this:

1. `spec/tools/Build-FogApiSpec.ps1` never gives a generated cmdlet an alias with the name of a
   hand-written function or a thin wrapper. It drops the alias and records it in the spec's
   `suppressedAliases`.
2. `Tests/FogApiSpec.Tests.ps1` ("exported names") fails if the manifest exports an alias with the
   same name as a function.

`Get-FogSetting` is a special case. The generated cmdlet replaced the hand-written file of the same
name. It accepts `-settingName` as an alias of `-name`, so `Set-FogSetting` still calls it the same
way.

## How the pairs compare

Against fog-dev (FOG 1.6.0-beta.5133), with no parameters, the eight read pairs return the same rows,
values and properties. The differences are in parameters and defaults:

| Pair | Difference |
|---|---|
| All eight getters | The generated getter adds `-id`, `-name`, `-First`, `-Skip`, `-PageSize`, `-NoAutoPage`, `-Count`, `-NamesOnly`, `-IdsOnly`. The wrapper has no parameters. |
| `Get-FogScheduledTasks` / `Get-FogScheduledTask` | The wrapper returns only **active** tasks (`scheduledtask/current`) unless `-all` is given. The generated getter returns every task. fog-dev had no scheduled tasks, so the comparison did not show this. |
| `Set-FogSetting` / `Update-FogSetting` | Different parameters. `Set-FogSetting -settingName/-settingID/-settingObj -value` resolves the setting by name. `Update-FogSetting -id ... -value` takes the id and also accepts `-name`, `-description` and `-category`. |

## Next decision

Choose one direction, per pair or for all of them:

**A. Converge on the generated cmdlet** (the plan's original intent). For each pair:

1. Make the generated cmdlet accept everything the wrapper accepted, with the same default. For
   example, `Update-FogSetting` takes `-settingName` and resolves the id, and
   `Get-FogScheduledTask` gets a switch for active tasks only.
2. Add a test that runs the wrapper's documented examples against the generated cmdlet.
3. Delete the wrapper's file, remove the pair's entry from `thinWrappers`, and let the builder put
   the old name back as an alias on the generated cmdlet.

Done this way, no caller breaks, and each name has one implementation.

**B. Keep the wrappers permanently.** Mark the classes in the overlay so that the generator does
not emit a duplicate getter, or emits it without an alias. This gives fewer commands, but leaves
plural and singular names side by side for different things.

Recommendation: **A**, one pair at a time, starting with the seven getters that already return the same result
with no parameters. `Get-FogScheduledTasks` and
`Set-FogSetting` go last, because they need new parameters on the generated side.
