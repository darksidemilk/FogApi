function Get-FogCoreObjectList {
<#
.SYNOPSIS
The -coreObject ValidateSet values for a given fog version.

.DESCRIPTION
GENERATED FILE. Do not edit. Rebuild with spec/tools/New-FogCoreObjectList.ps1.

Any version that is not 1.5 (1.6, 1.7 and later) gets the current list. It is
every route class the server serves, taken from
spec/fog-api-spec.json, which is built from the server's own OpenAPI document.
It used to be typed into Get-DynmicParam and had drifted by seven classes --
role, rolepermission, roleuserassociation, roleusergroupassociation, usergroup,
usergroupmember and filedeletequeue -- which made every L1 call for those fail
during parameter binding rather than at the server.

Two entries are not route classes and are kept deliberately, because removing a
ValidateSet entry breaks callers while adding one never does:

  unisearch        Find-FogObject's sentinel for a universal search
  siteassociation  a spelling older callers may already pass

The 1.5 list is hand-maintained: that line ships no schema manifest, so there is
nothing to generate it from, and a generated one would be a guess.

.PARAMETER version
The fog version string, as Get-FogVersion reports it.

.EXAMPLE
Get-FogCoreObjectList -version '1.6.0'

Returns the current class names. '1.7.0' and later return the same list.

.EXAMPLE
Get-FogCoreObjectList -version '1.5.10'

Returns the 1.5 class names.
#>
    [CmdletBinding()]
    param (
        [string]$version
    )

    process {
        # Only 1.5 gets the old list. Every other version, including 1.7 and
        # later, gets the list generated from the newest spec. This matches
        # Test-FogVerAbove1dot6, which treats anything that is not 1.5 as the
        # newer API. Matching '1.6*' here sent 1.7 to the 1.5 list, so every
        # class added in 1.6 failed parameter binding.
        if ($version -like '1.5*') {
            return @(
                'clientupdater', 'dircleaner', 'greenfog', 'group', 'groupassociation',
                'history', 'hookevent', 'host', 'hostautologout', 'hostscreensetting',
                'image', 'imageassociation', 'imagepartitiontype', 'imagetype',
                'imaginglog', 'inventory', 'ipxe', 'keysequence', 'macaddressassociation',
                'module', 'moduleassociation', 'multicastsession',
                'multicastsessionassociation', 'nodefailure', 'notifyevent', 'os', 'oui',
                'plugin', 'powermanagement', 'printer', 'printerassociation',
                'pxemenuoptions', 'scheduledtask', 'service', 'setting', 'snapin',
                'snapinassociation', 'snapingroupassociation', 'snapinjob', 'snapintask',
                'storagegroup', 'storagenode', 'task', 'tasklog', 'taskstate', 'tasktype',
                'unisearch', 'user', 'usercleanup', 'usertracking', 'virus'
            )
        }
        return @(
            'agentwake', 'architecture', 'bundle', 'bundleassociation', 'bundleitem', 'filedeletequeue',
            'group', 'groupassociation', 'groupbundleassociation', 'groupsoftwareassociation', 'hardwaremanufacturer', 'hardwaremanufactureralias',
            'hardwaremodel', 'hardwaremodelbundleassociation', 'hardwaremodelrule', 'history', 'hookevent', 'host',
            'hostautologout', 'hostdirectory', 'hostfactstate', 'hostnetwork', 'hostprinter', 'hostscreensetting',
            'hostsoftware', 'hostspooler', 'hostusersession', 'image', 'imageassociation', 'imagepartitiontype',
            'imagetype', 'inventory', 'ipxe', 'keysequence', 'macaddressassociation', 'module',
            'moduleassociation', 'multicastsession', 'multicastsessionassociation', 'nodefailure', 'notifyevent', 'os',
            'oui', 'plugin', 'powermanagement', 'printer', 'printerassociation', 'pxemenuoptions',
            'regprofile', 'role', 'rolepermission', 'roleuserassociation', 'roleusergroupassociation', 'scheduledtask',
            'setting', 'site', 'siteassociation', 'snapin', 'snapinassociation', 'snapingroupassociation',
            'snapinjob', 'snapintask', 'software', 'softwareassociation', 'softwarestatus', 'storagegroup',
            'storagenode', 'syncpath', 'syncpathassociation', 'task', 'tasklog', 'taskstate',
            'tasktype', 'unisearch', 'user', 'usergroup', 'usergroupmember', 'usertracking',
            'webhook'
        )
    }

}
