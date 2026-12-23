#
# What the generated cmdlets send, for each shape the emitter writes: list, get,
# create, update, delete and search. A fake server stands in below
# Invoke-FogApi (Invoke-RestMethod is mocked), so the verbose and debug streams
# are the real ones.
#
# Accepts the same container Data as the other files under Tests/ even though
# it does not use them. See Tests/Invoke-FogApi.Tests.ps1.
param(
    [switch]$RealServer,
    [string[]]$Function,
    [string]$CoverageReportPath
)

BeforeDiscovery {
    $root = Split-Path -Parent $PSScriptRoot
    $spec = Get-Content -LiteralPath (Join-Path $root 'spec/fog-api-spec.json') -Raw | ConvertFrom-Json
    $released = @(Get-Content -LiteralPath (Join-Path $root 'spec/released-cmdlets.txt') | Where-Object { $_ })
    $script:NewCmdlets = @($spec.functions |
        Where-Object { $_.status -in 'generate', 'replaces-thin-wrapper' -and $_.functionName -notin $released } |
        ForEach-Object { @{ Name = $_.functionName; Route = $_.routeName } })
}

Describe 'generated cmdlets' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '..' 'FogApi' 'FogApi.psd1') -Force
        # Not a real secret. The tests look for it in every stream.
        $script:Marker = 'marker-value-7f3a'
    }

    BeforeEach {
        $script:Calls = [System.Collections.Generic.List[object]]::new()
        Mock -ModuleName FogApi Get-FogServerSettings {
            [pscustomobject]@{ fogApiToken = 'a'; fogUserToken = 'b'; fogServer = 'fog-server' }
        }
        Mock -ModuleName FogApi Get-FogVersion { '1.9.0' }
        Mock -ModuleName FogApi Invoke-RestMethod {
            $script:Calls.Add([pscustomobject]@{ Method = "$Method".ToUpper(); Uri = "$Uri"; Body = $Body })
            $path = ("$Uri" -replace '^http://fog-server/fog/', '') -replace '\?.*$', ''
            $row = [pscustomobject]@{ id = 7; name = 'Lab' }
            if ("$Method" -ne 'GET') { return $row }
            if ($path -match '/count$') { return [pscustomobject]@{ total = 1 } }
            if ($path -match '/\d+$') { return $row }
            [pscustomobject]@{ recordsTotal = 1; recordsFiltered = 1; data = @($row) }
        }
    }

    It 'lists' {
        @(Get-FogBundle)[0].name | Should -Be 'Lab'
        $script:Calls[0].Method | Should -Be 'GET'
        $script:Calls[0].Uri | Should -Match '/fog/bundle(\?|$)'
    }

    It 'gets one by id, from a parameter and from the pipeline' {
        (Get-FogBundle -id 7).id | Should -Be 7
        ([pscustomobject]@{ id = 7 } | Get-FogBundle).id | Should -Be 7
        $script:Calls.Count | Should -Be 2
        $script:Calls | ForEach-Object { $_.Uri | Should -Match '/fog/bundle/7$' }
    }

    It 'creates, and sends only the bound fields' {
        New-FogBundle -name 'Lab' | Out-Null
        $script:Calls[0].Method | Should -Be 'POST'
        $script:Calls[0].Uri | Should -Match '/fog/bundle$'
        $script:Calls[0].Body | Should -Be '{"name":"Lab"}'
    }

    It 'updates, and sends only the bound fields' {
        [pscustomobject]@{ id = 7 } | Update-FogBundle -name 'Lab' | Out-Null
        $script:Calls[0].Method | Should -Be 'PUT'
        $script:Calls[0].Uri | Should -Match '/fog/bundle/7/edit$'
        $script:Calls[0].Body | Should -Be '{"name":"Lab"}'
    }

    It 'deletes' {
        Remove-FogBundle -id 7 -Confirm:$false | Out-Null
        $script:Calls[0].Method | Should -Be 'DELETE'
        $script:Calls[0].Uri | Should -Match '/fog/bundle/7/delete$'
    }

    It 'searches' {
        @(Find-FogBundle -stringToSearch 'Lab')[0].name | Should -Be 'Lab'
        $script:Calls[0].Method | Should -Be 'GET'
        $script:Calls[0].Uri | Should -Match '/fog/bundle/search/Lab'
    }

    It 'uses the paths a webhook has' {
        Get-FogWebhook -name 'Lab' | Out-Null
        Update-FogWebhook -id 7 -paused $false | Out-Null
        Remove-FogWebhook -id 7 -Confirm:$false | Out-Null
        $seen = @($script:Calls | ForEach-Object { '{0} {1}' -f $_.Method, (($_.Uri -replace '^.*/fog/', '') -replace '\?.*$', '') })
        $seen | Should -Be @('GET webhook', 'GET webhook/7', 'PUT webhook/7', 'DELETE webhook/7')
    }

    It '<Name> posts to <Path>, by id and from the pipeline' -ForEach @(
        @{ Name = 'Reset-FogWebhookSecret';  Path = 'webhook/7/rotate';             Impact = 'High' }
        @{ Name = 'Test-FogWebhook';         Path = 'webhook/7/test';               Impact = 'Medium' }
        @{ Name = 'Send-FogWebhookDelivery'; Path = 'webhook/delivery/7/redeliver'; Impact = 'Medium' }
    ) {
        & $Name -id 7 -WhatIf | Should -BeNullOrEmpty
        $script:Calls.Count | Should -Be 0

        (& $Name -id 7 -Confirm:$false).id | Should -Be 7
        [pscustomobject]@{ id = 7 } | & $Name -Confirm:$false | Out-Null
        $script:Calls.Count | Should -Be 2
        $script:Calls | ForEach-Object {
            $_.Method | Should -Be 'POST'
            $_.Uri | Should -Be "http://fog-server/fog/$Path"
            $_.Body | Should -BeNullOrEmpty
        }

        $binding = (Get-Command $Name).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
        $binding.ConfirmImpact | Should -Be $Impact
    }

    It 'reads every page of deliveries, and pipes them into Send-FogWebhookDelivery' {
        Mock -ModuleName FogApi Invoke-RestMethod {
            $script:Calls.Add([pscustomobject]@{ Method = "$Method".ToUpper(); Uri = "$Uri"; Body = $Body })
            if ("$Method" -eq 'POST') { return [pscustomobject]@{ id = 1; state = 'pending' } }
            # Two pages, with the unversioned envelope of the server.
            if ("$Uri" -match 'start=0&') {
                return [pscustomobject]@{ recordsReturned = 1; nextUrl = 'more'; data = @([pscustomobject]@{ id = 31; state = 'dead' }) }
            }
            [pscustomobject]@{ recordsReturned = 1; nextUrl = $null; data = @([pscustomobject]@{ id = 32; state = 'delivered' }) }
        }
        $rows = @([pscustomobject]@{ id = 7 } | Get-FogWebhookDelivery)
        $rows.id | Should -Be @(31, 32)
        $script:Calls[0].Uri | Should -Match '/fog/webhook/7/deliveries\?'

        $rows | Where-Object state -eq 'dead' | Send-FogWebhookDelivery | Out-Null
        $script:Calls[2].Uri | Should -Match '/fog/webhook/delivery/31/redeliver$'
        $script:Calls.Count | Should -Be 3
    }

    It '<Command> asks <Questions> time(s)' -ForEach @(
        @{ Command = 'New-FogBundle -name x -Confirm';           Questions = 1 }
        @{ Command = 'Update-FogBundle -id 7 -name x -Confirm';  Questions = 1 }
        @{ Command = 'Remove-FogBundle -id 7 -Confirm';          Questions = 1 }
        @{ Command = 'Remove-FogBundle -id 7';                   Questions = 1 }
        @{ Command = 'Reset-FogWebhookSecret -id 7 -Confirm';    Questions = 1 }
        @{ Command = 'Test-FogWebhook -id 7 -Confirm';           Questions = 1 }
        @{ Command = 'Send-FogWebhookDelivery -id 7 -Confirm';   Questions = 1 }
        # One question for each object: a yes covers only the object it names.
        @{ Command = '7, 8 | Remove-FogBundle';                  Questions = 2 }
        @{ Command = '7, 8 | Update-FogBundle -name x -Confirm'; Questions = 2 }
    ) {
        # A host that answers Yes and counts the questions.
        if (-not ('FogTestHost' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Globalization;
using System.Management.Automation;
using System.Management.Automation.Host;
using System.Security;
public class FogTestUI : PSHostUserInterface {
    public int Questions;
    public override PSHostRawUserInterface RawUI { get { return null; } }
    public override Dictionary<string, PSObject> Prompt(string c, string m, Collection<FieldDescription> d) { throw new NotSupportedException(); }
    public override int PromptForChoice(string c, string m, Collection<ChoiceDescription> o, int d) { Questions++; return 0; }
    public override PSCredential PromptForCredential(string c, string m, string u, string t) { throw new NotSupportedException(); }
    public override PSCredential PromptForCredential(string c, string m, string u, string t, PSCredentialTypes a, PSCredentialUIOptions o) { throw new NotSupportedException(); }
    public override string ReadLine() { throw new NotSupportedException(); }
    public override SecureString ReadLineAsSecureString() { throw new NotSupportedException(); }
    public override void Write(string v) { }
    public override void Write(ConsoleColor f, ConsoleColor b, string v) { }
    public override void WriteLine(string v) { }
    public override void WriteErrorLine(string v) { }
    public override void WriteDebugLine(string v) { }
    public override void WriteVerboseLine(string v) { }
    public override void WriteWarningLine(string v) { }
    public override void WriteProgress(long s, ProgressRecord r) { }
}
public class FogTestHost : PSHost {
    public readonly FogTestUI TestUI = new FogTestUI();
    private readonly Guid id = Guid.NewGuid();
    public override CultureInfo CurrentCulture { get { return CultureInfo.InvariantCulture; } }
    public override CultureInfo CurrentUICulture { get { return CultureInfo.InvariantCulture; } }
    public override Guid InstanceId { get { return id; } }
    public override string Name { get { return "FogTestHost"; } }
    public override Version Version { get { return new Version(1, 0); } }
    public override PSHostUserInterface UI { get { return TestUI; } }
    public override void EnterNestedPrompt() { }
    public override void ExitNestedPrompt() { }
    public override void NotifyBeginApplication() { }
    public override void NotifyEndApplication() { }
    public override void SetShouldExit(int c) { }
}
'@
        }
        $testHost = [FogTestHost]::new()
        $iss = [System.Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
        if ($IsWindows -or $PSVersionTable.PSEdition -eq 'Desktop') { $iss.ExecutionPolicy = 'Bypass' }
        $runspace = [runspacefactory]::CreateRunspace($testHost, $iss)
        $shell = [powershell]::Create()
        try {
            $runspace.Open()
            $shell.Runspace = $runspace
            $null = $shell.AddScript({
                param($Manifest, $Command)
                $ErrorActionPreference = 'Stop'
                Import-Module $Manifest -WarningAction SilentlyContinue
                $global:Sent = 0
                & (Get-Module FogApi) {
                    function script:Get-FogServerSettings { [pscustomobject]@{ fogApiToken = 'a'; fogUserToken = 'b'; fogServer = 'fog-server' } }
                    function script:Get-FogVersion { '1.9.0' }
                    function script:Invoke-RestMethod { $global:Sent++; [pscustomobject]@{ id = 7 } }
                }
                $null = Invoke-Expression $Command
                $global:Sent
            }).AddArgument((Join-Path $PSScriptRoot '..' 'FogApi' 'FogApi.psd1')).AddArgument($Command)
            $sent = $shell.Invoke()
            $sent[-1] | Should -Be $Questions -Because 'each question got a yes, so each object is sent once'
            $testHost.TestUI.Questions | Should -Be $Questions
        } finally {
            $shell.Dispose()
            $runspace.Dispose()
        }
    }

    It 'returns the new webhook secret, and shows it on no other stream' {
        InModuleScope FogApi {
            Mock Invoke-RestMethod {
                # Invoke-RestMethod shows the answer on the debug stream.
                Write-Debug 'answer marker-value-7f3a'
                [pscustomobject]@{ id = 7; secret = 'marker-value-7f3a' }
            }
        }
        $all = @(Reset-FogWebhookSecret -id 7 -Confirm:$false -Verbose -Debug *>&1)
        $records = @($all | Where-Object { $_ -is [System.Management.Automation.InformationalRecord] })
        $answer = @($all | Where-Object { $_ -isnot [System.Management.Automation.InformationalRecord] })
        $answer.Count | Should -Be 1
        $answer[0].secret | Should -Be $script:Marker
        $records.Count | Should -BeGreaterThan 0
        $records | ForEach-Object { "$_" } | Should -Not -Match $script:Marker
    }

    It 'sends a one-item list as a list' {
        New-FogWebhook -url 'https://example.com/' -events 'task.failed' | Out-Null
        ($script:Calls[0].Body | ConvertFrom-Json).events -is [array] | Should -BeTrue
    }

    It 'shows no field value on the <Stream> stream' -ForEach @(
        @{ Stream = 'verbose' }, @{ Stream = 'debug' }
    ) {
        # Invoke-RestMethod shows the body on the debug stream. This mock does
        # the same. It is made in the module, so it sees the preferences there.
        InModuleScope FogApi {
            $script:SentBodies = @()
            Mock Invoke-RestMethod {
                Write-Debug "body $Body"
                $script:SentBodies += $Body
                [pscustomobject]@{ id = 7 }
            }
        }
        $on = @{ $Stream = $true }
        $out = @(
            New-FogWebhook -url "https://example.com/$script:Marker" @on *>&1
            Update-FogWebhook -id 7 -settings @{ url = "https://example.com/$script:Marker" } @on *>&1
        )
        $sent = InModuleScope FogApi { $script:SentBodies }
        @($sent | Where-Object { $_ -match $script:Marker }).Count | Should -Be 2
        $out | ForEach-Object { "$_" } | Should -Not -Match $script:Marker
    }

    It 'gives the server''s reason when an older server lacks the route' {
        Mock -ModuleName FogApi Invoke-FogApi { throw 'FOG API GET http://fog-server/fog/bundle failed with HTTP 404: Not Found' }
        { Get-FogBundle } | Should -Throw '*HTTP 404*'
    }

    It '<Name> sends nothing with -WhatIf and asks as its verb requires' -ForEach (
        $script:NewCmdlets | Where-Object { $_.Route -in 'create', 'update', 'delete' }
    ) {
        $cmd = Get-Command $Name
        $binding = $cmd.ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
        $binding.SupportsShouldProcess | Should -BeTrue
        $binding.ConfirmImpact | Should -Be $(if ($Route -eq 'delete') { 'High' } else { 'Medium' })

        $bound = @{ WhatIf = $true }
        foreach ($p in $cmd.Parameters.Values) {
            $required = @($p.Attributes | Where-Object { $_ -is [Parameter] -and $_.Mandatory }).Count -gt 0
            if (-not $required) { continue }
            $set = $p.Attributes | Where-Object { $_ -is [ValidateSet] } | Select-Object -First 1
            $bound[$p.Name] = if ($set) { $set.ValidValues[0] } else { 1 }
        }
        & $Name @bound | Should -BeNullOrEmpty
        $script:Calls.Count | Should -Be 0
    }
}
