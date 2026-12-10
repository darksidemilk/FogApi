# Release Notes

## 11.x

### 2612.11.4

	Release: type data and portable paths in the published module (#91)

The published module now registers its type data: hosts show id, name, description and ip by default, and have ToString, Refresh/Deploy/Cancel and SysUuid. No earlier release had it, because build.ps1 never added the Register-FogTypeData call. The lib, bin and tools paths now use Join-Path, so the published module can create its settings file on Linux and macOS. The release now stops before publishing if the built module has no type data. Details: #90.
see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2612.11.3

	Release: FOG 1.7 support and type data fix (#88)

FOG 1.7 support: on FOG 1.7 the -coreObject check used the 1.5 class list, so every class added in 1.6 failed. Every version other than 1.5 now gets the current list, which also gains syncpath and syncpathassociation (new in FOG 1.7.0). Type data is registered again: 2612.11.2 left it out, so hosts showed every property and had no ToString, Refresh/Deploy/Cancel or SysUuid. Details: #87.
see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2612.11.2

	Release 2612.11.1: FOG 1.6 fixes, full list paging, generated cmdlets, and UEFI netboot (#84)

Major release. Lists are read in full past FOG 1.6's 10,000 row cap. Get-FogHost -macAddr/-uuid and Get-LastImageTime work on FOG 1.6, and the module works on Linux and macOS. Task request bodies are built by the FogTaskRequest class. Adds 166 cmdlets generated from FOG 1.6's OpenAPI document, Get-FogObject -Filter, and one-shot UEFI netboot (Set-WinBootNext). 13 helpers are now public. Breaking: the Get-FogGroup alias is now Get-FogHostGroups (call Get-FogHostGroup). Full details: #82 and #83.
 - publish build for 2612.11.1
see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2612.11.1

	Release 2612.11.1: FOG 1.6 fixes, full list paging, generated cmdlets, and UEFI netboot (#84)

Major release. Lists are read in full past FOG 1.6's 10,000 row cap. Get-FogHost -macAddr/-uuid and Get-LastImageTime work on FOG 1.6, and the module works on Linux and macOS. Task request bodies are built by the FogTaskRequest class. Adds 166 cmdlets generated from FOG 1.6's OpenAPI document, Get-FogObject -Filter, and one-shot UEFI netboot (Set-WinBootNext). 13 helpers are now public. Breaking: the Get-FogGroup alias is now Get-FogHostGroups (call Get-FogHostGroup). Full details: #82 and #83.
see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log## 10.x

### 2607.10.2

	Backfill Expected output: examples for the remaining public functions (#60)  * Publish a Testing Validation page with the latest test/coverage snapshot  Adds docs/TestValidation.md as a new top-level nav entry - a published, readable snapshot of the most recent Invoke-FogApiTests.ps1 run (24/24 tests, grouped by file) and the full parameter-set coverage checklist (13/94 annotated), rendered as real checkboxes via the site's existing pymdownx.tasklist extension rather than requiring anyone to open the raw NUnit XML or CI artifacts. Cross-linked from Contributing.md.  This is a manually-refreshed snapshot, not a live/auto-regenerated dashboard - verified with mkdocs build --strict.  Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com> Claude-Session: https://claude.ai/code/session_01AJuKR3A2Vy9mPbKNrRLVED  * Backfill Expected output: examples for the remaining public functions  Extends the mocked example-test framework (Tests/FogApi.TestHelpers.psm1) with fixtures/routes for groups, snapins, settings, tasks, images, and mac address associations, and annotates ~35 previously-unannotated functions across those areas plus the generic CRUD/search wrappers.  Along the way, testing against the mocks surfaced several real bugs that are fixed here: - Get-LastImageTime's `byHost` parameter set: `$_` inside a `switch   ($PSCmdlet.ParameterSetName)` block refers to the switch subject, not   pipeline input, so `if ($null -ne $_) { $fogHost = $_ }` was silently   clobbering the bound $fogHost parameter with the parameter-set-name   string. Also fixed the sibling `byHostID` branch never setting $HostID. - Get-FogHostMacs/Get-FogHostAssociatedSnapins/Set-FogSnapins/Start-FogSnapins   each defaulted a parameter to an eager `(Get-FogHost)`/`((Get-FogHost).id)`   call that PowerShell evaluates regardless of which parameter set is   actually selected. Made these lazy (only resolved when truly needed)   instead of unconditional. - Remove-UsbMac: `$macList.Remove($_)` (List<T>.Remove returns bool)   was leaking its return value into the function's output. - Repair-FogSnapinAssociations: one branch's status string wasn't piped   to Out-Host like its sibling, so it leaked into the return value. - Remove-UsbMac's own example referenced a nonexistent alias/parameter;   Find-FogObject's third example had a `-stringToSeach` typo and a stray   quote; Add-FogResultData's and Get-LastImageTime's examples referenced   undefined variables. - FogApi.psd1 was missing `Get-PendingMacsForHost` from AliasesToExport   even though the function declares it.  Also documents the intentional coverage-report gaps (Windows-only and local-file-only functions, current-host-dependent examples, the CRUD wrappers' own bare invocation) in docs/Contributing.md, and refreshes docs/TestValidation.md and docs/commands/*.md from the full suite run (69/69 passing locally, 50/94 parameter sets now annotated).  ---------  Co-authored-by: Claude <noreply@anthropic.com>
see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log#

### 2607.10.1

	Restore Pester work lost during the #55/#56/#57 merge-conflict resolution (#58)

 (#59)

* Add group membership CRUD and group task/settings cmdlets

Adds Add-FogHostGroup/Remove-FogHostGroup to manage group membership,
Update-FogGroup to edit a group's own fields, and Send-FogGroupTask to
queue a task against every host in a group at once, closing the gap
called out in #28 where only read/get group functions existed.

Closes #28

* Fix Send-FogGroupTask scheduled-task JSON against verified FOG API

Cross-checked against FOGProject/fogproject (working-1.6 and dev-branch,
identical on both): the scheduledtask table has no groupID column, so a
group scheduled task must set isGroupTask=1 and reuse hostID to hold the
group id, and the generic create route only maps JSON keys that match
its databaseFields exactly, so the task name must be sent as "name" not
"taskName". Add-FogHostGroup/Remove-FogHostGroup/Update-FogGroup were
verified correct as originally written.

* Add named parameters for every Update-FogGroup field

Replaces the hashtable-only interface with explicit named parameters
(Name, Description, Building, Kernel, KernelArgs, KernelDevice, Init,
Hosts, Snapins, Printers, Modules, ImageID) for tab-completable
discoverability, matched to Group's actual databaseFields/edit-route
handling verified against the fog server source. Also supports piping
in a group object (e.g. from Get-FogGroups), editing its scalar
properties directly, and passing it straight back in - those fields
are picked up automatically, with named parameters always taking
precedence. The hashtable -settings param remains as an escape hatch.

* Document that FOG GUI-displayed API tokens are base64-encoded

The fog server has base64-decoded the fog-api-token/fog-user-token
headers since the REST API was introduced (April 2017, identical in
1.5.x stable and working-1.6). The web ui displays both tokens
base64-encoded, so copying them verbatim from the ui - as this module
instructs - has always yielded the correct wire form. Note this in the
Set-FogServerSettings help and README so anyone sourcing a token from
the database directly (raw hex) understands why that fails with a 403.
No transport changes; Invoke-FogApi is correct as-is.

* Run CI on PRs into dev too, and enforce master only merges from dev

build-test.yml's build+test jobs now also run on pull requests targeting
dev, not just master - pure validation (module builds, Pester passes), no
publish/release side effects since tag-and-release.yml is unchanged and
still only fires on a merge to master.

Adds an enforce-dev-to-master job that fails a PR into master whose head
branch isn't dev, addressing exactly the mistake that led to the
accidental master merge/premature release documented in issue #52. This
makes the violation visible as a failing check; making it a hard block
still requires a one-time branch protection rule (require this check to
pass) since no tool here can set that GitHub setting directly.

* Add example tests for the group membership cmdlets

Annotates one example per parameter set (8 total) on Add-FogHostGroup,
Remove-FogHostGroup, Update-FogGroup, and Send-FogGroupTask with the
Expected output: convention, adds the four to the examples pilot list,
and extends the mock with group, groupassociation, and scheduledtask
routes plus matching fixtures. Coverage report goes from 5 to 13
annotated parameter sets. All examples also verified unmocked with
-RealServer against a live fog server seeded to match the fixtures;
7 of 8 pass there - the immediate-task example documents the mocked
task-create fixture shape, same as the existing Send-FogWolTask
convention (a real server returns an empty body for task creation).

* Add dependencies and enforce build order in workflow

* Remove dependency on enforce-dev-to-master

* Fix merge conflict in build-test.yml: keep test job from dev branch

* Update FogApi.psd1

Major change

* Restore Pester work lost during the #55/#56/#57 merge-conflict resolution (#58)

* Restore the Contributing nav entry dropped during merge conflict resolution

docs/Contributing.md has been present on dev and master since PR #54, but
mkdocs.yml's nav entry pointing to it got dropped somewhere in the PR
#55/#56/#57 merge conflict resolutions that followed - the page existed
but wasn't reachable from the site nav. Verified with a real mkdocs build
that it renders and links correctly again.

* Restore files lost during the PR #55/#56/#57 merge-conflict resolution

An automated merge-conflict resolution while merging PR #57 into dev
(commits a60dc61/75957b6, "accepting incoming (dev branch) changes") ended
up doing the opposite of what its own message says for a large chunk of
files: it silently reverted most of PR #54's pilot Pester work on dev
(and, since PR #56 later merged dev into master, on master too), while
PR #55's separately-added files survived since they never touched the
same conflict.

Lost and now restored to their PR #54 state: CLAUDE.md, Invoke-FogApiTests.ps1,
five Tests/Fixtures/*.json fixtures, Tests/FogApi.Coverage.Tests.ps1,
Tests/Invoke-FogApi.Tests.ps1, the Expected output: annotations on all 8
original pilot functions' .EXAMPLE blocks, and the TestResults/site entries
in .gitignore. Tests/placeholder.md, which the resolution resurrected, is
deleted again. Confirmed the current tree now diffs at zero against the
last known-good commit (eb54b20, the PR #55 merge) except for two later,
legitimate changes that are kept as-is: build-test.yml's `test: needs:
build` and FogApi.psd1's version bump to 2606.10.0.

Verified: full Pester suite passes locally (24/24, up from the CI-breaking
0 caused by Invoke-FogApiTests.ps1 being missing entirely), and
`mkdocs build --strict` renders docs/Contributing.md in the nav again.

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

## 9.x

### 2607.9.28

	Merge pull request #53 from darksidemilk/claude/pester-tests-github-action-lfvrri

Add CLAUDE.md with build/architecture guidance

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2606.9.27

	Merge pull request #49 from darksidemilk/dev

Fixed cim vs wmi command, Add foghostid param option for reset-hostencryption, and add more examples to docs

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2509.9.26

	Fix getting active scheduled tasks without accidentally creating empty scheduled tasks. - Merge pull request #47 from darksidemilk:dev

Relates back to #41 enforcing the POST on Get requests with a body could cause a race condition where FOG would create empty tasks. This has been fixed in FOG 1.6 and now prevented here as well by using the /current uri path when getting active/current scheduled tasks.
Also did some other general cleanup.

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2509.9.25

	Merge pull request #45 from darksidemilk/dev

allow pushing multiple pxe boot options to top of boot order

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2509.9.24

	Allow pushing multiple pxe boot options to top of boot order (#43)

* Allow pushing multiple pxe boot options to top of boot order rather than only the first one found

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2508.9.23

	Fix #41 and add some other user experience improvements (#42)

* Error in send-fogimage command
Fixes #41 When powershell 5.1 is used, invoke-restmethod and invoke-webrequest don't auto change the method from GET to POST when a body exists in the call. Added a check in invoke-fogapi for if body is not null and method is get, when true will change to a POST method.
* Also added a failsafe try/catch in Get-FogScheduledTasks in case this still happens somehow. It will catch if the result is null.
* Also found that active tasks weren't always being force closed with -force. Changed the null/count check for active tasks to ensure they get canceled when -force is used with send-fogimage and ensured that both existing scheduled tasks and active tasks are checked for by separating their if/else branches.

* Minor changes to setting fog settings. Fixing erroneous error when setting the security of the settings file as a standard user, set-acl was displaying an error even though it was being caught and falling back to icacls which works for a standard user. Also changed to using the internal Test-StringNotNullOrEmpty function for null checks when setting settings.

* Add how to download and import a temp version of the dev branch module.

* Add linux compatible dev import in readme.

* Fixed a warning message typo

* Pull help text from default settings file instead of hard coding it so only 1 place to update. Also testing for whitespace in apitokens and server name as a fallback for testing validity. Added a catch for if the fogserver name is specified as just a hostname, it will prepend http:// in this case and display a warning.

* added a timer so linux users can read the warning before the editor opens to manually edit the settings file

* display message about the wait before opening the commandline editor for linux users

* default to vi instead of nano

* added Quick vi/nano edit tips

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2506.9.22

	Merge pull request #39 from darksidemilk/dev

Did further testing on more complicated use cases and made sure they all worked as intended.
Added support for bypassbitlocker flag.
Updated github release notes template to include version specific links for psgallery and chocolatey resolving issue #24 and made progress on #33

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2506.9.21

	Merge pull request #38 from darksidemilk/dev

fix -nosnapins paramset issues and scheduled task creation so send-fogimage can create scheduled deploy tasks correctly.

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2506.9.20

	Merge pull request #37 from darksidemilk/dev

make sure scheduled tasks are also found and removed if present and -force is used.
Made sure to add -force switch to the help doc. Added some more examples to the help as well.
Realized I missed these things 2 seconds after queueing the last release...


see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2506.9.19

	Merge pull request #36 from darksidemilk/dev

Fix parameter set conflict issues in send-fogimage

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2505.9.18

	Merge pull request #34 from darksidemilk/dev

Bug fixes, Readme typo updates, help additions

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2411.9.17

	Update receive-fogimage and test choco publish (#31)

* Fix some typos in descriptions and add step in Remove-ModuleManually to remove the parent install folder if no other versions exist.

* Update README.md

markdown fixes and spell checking

* Add error handling if a module path doesn't exist for choco package install template

* Should resolve Add pipeline and task options to Receive-FogImage #29

---------


see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2409.9.16

	add publishing chocolatey package to release flow (#22)

* Updated docs to be more unified in their appearance where information is purposely duplicated.

* Added icon to module files and included staically.io cdn version of icon in manifest. Unified the manifest description with the Readme as the manifest description is  used in choco package description.
Want to be sure any new user gets the same information now matter how they find the module.

* Added chocolatey packaging that includes the psgetmoduleinfo.xml to install the module in an alternative method outside of psget and psresourceget while maintaining compatibility with psget and psresourceget.
Also reordered some functions in the build script and made other various improvements to the build process.

* Added comment in the set-fogserversettings function help and a warning when running in linux about paste issues that sometimes occur when running set-fogserversettings -interactive.

* Updated and unified various docs, added icon packaging with best practicies for chocolatey and psgallery. Updated chocolatey packaging and build functions. Updated docs for set-fogserversettings.md and added psresourceget methods to invoke-modulebuild for test builds to use the same methodology as prod builds

* use '-' instead of '*' in markdown formats

* verbage fix and add forums link

* unify the overview docs

* Fix choco template issue of typo of folder name sources vs files

* Shortened the manifest and nuspec description

* Update files section of nuspec to properly include the module files

* Added gpu properties to get-foginventory for upcoming add of gpu info to fog inventory records and fixed missing functions in in get-winbcdpxeid

* Added nuspec and psgetmodule info templates

* Updates to release note formatting, manifest description format, and build script improvements

* Updated Send-FogImage with params for 1.6 and added switch options and autocomplete for available fog images. Also added a basic Set-FogHostImage function, needs to be further flushes out but the basic functionality is there.

* Filter out rdp display driver when getting host inventory details and append video memory in GB to each adapter name

* revert change of appending gpu ram as it doesn't work for all gpus equally

* Update tag-and-release.yml - Comment out the choco community publish, will continue to have the choco nupkg attached to the release until the first version is approved.

see https://fogapi.readthedocs.io/en/latest/ReleaseNotes/ for full historical change log

### 2409.9.15

	revert change of appending gpu ram

### 2409.9.14

	Filter out rdp display driver when getting host inventory details and append video memory in GB to each adapter name

### 2409.9.13

	Updated Send-FogImage with params for 1.6 and added switch options and autocomplete for available fog images. Also added a basic Set-FogHostImage function, needs to be further flushes out but the basic functionality is there.



### 2409.9.12

	Updated choco build and build function formatting operations further

### 2409.9.11

	Updated choco build to reformat release notes and description

### 2409.9.10

	Updated release note formatting in manifest to always link to full change log

### 2409.9.9

	Adding choco package template for source url and fix releasenote md formattinc in nuspec

### 2409.9.8

	Added gpu properties to get-foginventory for upcoming add of gpu info to fog inventory records and fixed missing functions in in get-winbcdpxeid


### 2409.9.7

	Fix choco package building issue where not all files were being properly included in the package

### 2409.9.6

	Fix choco template issue of typo of folder name sources vs files

### 2409.9.5

	Updated and unified various docs, added icon packaging with best practicies for chocolatey and psgallery. Updated chocolatey packaging and build functions.

### 2409.9.4

	Adding Chocolatey package and updates to auto adding various assets to each release. 
	Also updated some manifest things.
	No Code changes, really just a maintenance release

### 2408.9.3

	Fix missing release note and try using fregante/setup-git-user@v2.0.2 to ensure publish build and commit gets pushed

### 2408.9.2

	# 2408.9.2

	Release Commit of Major Changes (some changes in other commits)
	- Handled Auto add aliases on build #9 so added aliases are available to users.
	- Implemented Add foghost name tab completion #8
	- Added github actions for testing build and releasing versions
	- Fixed issue with getting fog inventory in 1.6
	- Implemented #16 for getting and setting fog global settings in fog 1.6
	- Implemented #14 for getting the fog version
	- Implemented #13 for invoking wol task for a host
	- Added basic pipeline functionality for foghost objects in all applicable functions.
	- Made it possible to send multiple specified snapins in a single start-fogsnapin call
	- Added tab completion of server specific host names and snapin names in various functions like get-foghost, start-fogsnapin. set-fogsnapins, remove-usbmac
	- removed advanced function begin/end blocks where they weren't being used as such, kept things in process block
	- implemented Add https option to fog server settings #15 by making it so you can put http://fogserver or https://fogserver or fogserver as the fogserver property in settings to implement that change with minimal issues with existing setting configs. Added an enable-FogApiHTTPS funcction as well as a disable to easily enable that.
	- Implemented Add function for attempting to set windows machine to boot to pxe from within windows #17

### 2408.9.1

	resolves Auto add aliases on build #9 
	
### 2408.9.0

	Major version doc updates, added many new functions and implemented some pipeline functionality

## 6.x

### 2408.6.15

	Implemented geting and setting fog settings in fog 1.6. Setting names support tab complete of names


### 2408.6.14

	Made basic implementation for getting all fog settings or individual setting. Dynamic Tab completer not quite working, may put in a static list or a list that gets updated on import?
	
### 2408.6.13

	general updates and bug fixes
### 2408.6.12

	general updates and bug fixes


### 2408.6.11

	Fix get-fogversion if before version 1.6 or if error on info page

### 2408.6.9

	Created Get-FogVersion and implmented check for 1.6 version
	so correct dynamic parameters are used for 1.5.x vs 1.6
	Also added a separate build test script for running a build test
	on each push.

### 2311.6.4

	typo bug fix there was a stray extra character. Also added switch for Set-FogSnapins called -repairBeforeAdd to allow running the repair before attempting to add. Also added in more try catch logic to set-fogsnapins. Also cleaned up release notes in manifest to just include the latest release to allow for faster import of module


### 2310.6.3

	fixed missing aliases to export

### 2310.6.2

	fixed duplicate release notes in manifest

### 2310.6.1

	Added new snapin association functions for removing invalid entries and preventing any existing invalid associations from causing an error

## 5.x

### 2304.5.41

	Fix build versioning

### 2302.5.40

	Fix Test-path negation test

### 2302.5.39

	fix test-path error

### 2302.5.38

	general updates and bug fixes

### 2302.5.37

	Fix Test-path negation test

### 2302.5.36

	Fix Test-path negation test

### 2302.5.35

	general updates and bug fixes

### 2302.5.34

	general updates and bug fixes

### 2302.5.33

	added -exactnames switch to set-fogsnapins to allow match or eq matching of given snapin names

### 2302.5.32

	Make set security of settings file have less output. Added example and notes to update-fogobject concerning host updates where name isn't changing. Also added condition for a future change to location of fog log in windows

### 2302.5.31

	general updates and bug fixes

### 2302.5.30

	general updates and bug fixes

### 2302.5.29

	general updates and bug fixes

### 2302.5.28

	general updates and bug fixes

### 2302.5.27

	general updates and bug fixes

### 2302.5.26

	add default value to input validator to assume current host when none is given

### 2302.5.25

	add input validation to foghostmac functions via new resolve-hostid command that will get the hostid for foghost objects, or a hostname or an actual int. ALso validates that the id exists on a valid host

### 2302.5.24

	fix interactive server settings setter, it wasn't updating the parent object variable after grabbing the input

### 2302.5.23

	Add-FogHostMac - add a check for existing mac association and allow a -forceUpdate switch to change what host a mac is associated to

### 2302.5.22

	add a check for existing mac association

### 2302.5.21

	add a check for existing mac association

### 2302.5.20

	general updates and bug fixes


### 2302.5.16

	general updates and bug fixes

### 2302.5.15

	Not using alias urls for create and edit

### 2302.5.14

	don't attempt to convert body to string

### 2302.5.13

	general updates and bug fixes

### 2302.5.12

	general updates and bug fixes

### 2302.5.11

	general updates and bug fixes

### 2302.5.10

	reverted get-foghostgroup to not use find-fogobject, updated find-fogobject output for universal search. Added a null check to add-resultdata in cases where no result was found in get-fogobject. General fixes for fog 1.6 compatibility

### 2302.5.9

	testing find-fogobject uni search result

### 2302.5.8

	revert get-foghostgroup to get-fogobject method, find-fogobject needs work

### 2302.5.7

	missed a .data in get-foghostgroup

### 2302.5.6

	get-foghost quick fix for having all fields

### 2302.5.5

	testing get-foghost quick fix

### 2302.5.4

	Make sure get-foghost returns the full host field output after finding the host from the limited field version result of all hosts

### 2302.5.3

	Make sure get-foghost returns the full host field output after finding the host from the limited field version result of all hosts

### 2302.5.2

	removed outdated release notes to meet the 10000 character limit

### 2302.5.1

	BREAKING CHANGES. While I did try to keep things as compatible as possible, there is a chance of a breaking change.
    In the interest of moving to fog 1.6 we are changing the output of get-fogobject and the new find-fogobject to always have all the resulting objects in a .data
    property instead of a property named for the bject type (i.e. hosts, snapins, tasks, etc). This simplifies the structure and makes the api module
     compatible with both 1.5.x and 1.6+ versions. If you are using fog 1.5.x the old property names will be kept so if you have existing scripts that reference the
     result properties like .hosts, .snapins, etc they'll need to be changed to use .data to work with fog 1.6
    I changed the output of all the helper functions that utilize Get-FogObject (i.e. Get-FogHosts, Get-FogImages, Get-FogSnapins) to use the new data property in their return values so they should work out of the box with fog 1.6 anywhere they're being used.
    Additionally, I also added a Find-FogObject function that has working search functionality. For fog 1.5.x you can search in specific object types.
    i.e. Find-FogObject -type search -coreObject host -stringtosearch 'computerName' will find all fog host objects that match 'comptuerName' in any field values.
    You could also search for hosts with a given mac, or snapins of a given name, etc.
    For fog 1.6 you can omit -coreObject and should be able to do a universal search of all fog fields
     The helper function Get-FogGroupByName now uses find-fogobject for a faster search by name. Additional helpers like Find-FogHost, Find-FogSnapin may be added
    in the future.

## 4.x

### 2209.4.7

	general updates and bug fixes

### 2209.4.6

	general updates and bug fixes

### 2209.4.5

	make aliases with unapproved verbs and use approved verbs for main name of deploy and capture image functions. So the main names are Send-FogImage to deploy an image to a host and Receive-FogImage will capture an image from a host. This will get rid of the warning on import

### 2209.4.4

	make aliases with unapproved verbs and use approved verbs for main name of deploy and capture image functions. So the main names are Send-FogImage to deploy an image to a host and Receive-FogImage will capture an image from a host. This will get rid of the warning on import

### 2209.4.3

	make aliases with unapproved verbs and use approved verbs for main name of deploy and capture image functions. So the main names are Send-FogImage to deploy an image to a host and Receive-FogImage will capture an image from a host. This will get rid of the warning on import

### 2209.4.2

	general updates and bug fixes

### 2209.4.1

	increment version

## 3.x

### 2208.3.6

	updated aliases for receive-image to remove unapproved verb warnings. Updated path to api-settings.json file to work with other operating systems universally by using the home variable in a user's context. Fixed issues with set-fogserversettings so it flows better when you give some but not all parameters. Updated readme and about to include set-fogserversettings instructions more explicitly

### 2208.3.5

	general updates and bug fixes

### 2208.3.4

	general updates and bug fixes

### 2208.3.3

	minor syntax issue fixes for deploy and capture, and added missing example description

### 2208.3.2

	general updates and bug fixes

### 2208.3.1

	- Added serialnumber option for Get-FogHost - Added faster processing for Get-FogHost -hostid so it gets it directly rather than getting all hosts and then searching- Added Get-LastImageTime function to get a hosts last image history log entry, can search for the host by serialnumber (prompts for barcode input by default)

### 2208.3.0

	adding deploy and capture functions, using ciminstance instead of wmi for get-foginventory for powershell core compatibility, adding start-fogsnapin single snapin functionality. Also added get-fogimages helper function to get all fog images that currently exist in the fog server. Closes #2 Closes #4

## 2.x

### 2103.2.12

	updated set-fogsnapin help

### 2103.2.11

    Updated aliases to export in manifest to include all created aliases

### 2103.2.10

	Fixed Get-FogGroups and added a simple new-foghost function

### 2004.2.2.7

	Fix add-foghostmac and various other functions that were using 1 and 0 instead of the proper string form of '1' and '0' so that the database handles the input properly. Fixed Start-FogSnapins so it doesn't stop all pending tasks for all hosts, it will only cancel any existing snapin tasks for the specified host before starting the new tasks

### 2004.2.2.6

	general updates and bug fixes

### 2004.2.2.5

	general updates and bug fixes

### 2004.2.2.4

	Changed get-macsforhost to Get-FoghostMacs. Added output if get-foghost returns multiple hosts

### 2004.2.2.3

	fix release note formatting error

### 2004.2.2.2

	added try catch for ciminstance for powershell 7 compatibility in windows when getting the current foghost without params

### 2004.2.2.1

    - Mainly a bug fix release for issues with pending mac handling.Ended up adding some extra helper functions along the way
    - Added more get functions for ease of use including
        - Get-FogGroupAssociations
        - Get-FogGroupByName
        - Get-FogGroups
        - Get-FogHostGroup (replaces Get-FogGroup, but kept Get-FogGroup as an alias as to not break anyones scripts)
        - Get-FogMacAddresses (has alias of Get-FogMacs)
        - Get-MacsForHost
    - Fixed Approve-FogPendingMac so it makes a given mac not pending instead of keeping it pending
    - Fixed Get-PendingMacsForHost so it uses less pipeline and more separate commands that was causing it to return all pending macs in some cases, rather than just for a given host
    - Added hostID param to get-foghost so you can get a host from the internal hostID if you already have that




