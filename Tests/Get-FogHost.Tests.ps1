#
# Get-FogHost -macAddr and -uuid on FOG 1.6.
#
# FOG 1.6 builds the host list from the web grid's columns, which carry no macs
# and no inventory. Get-FogHost matched -macAddr against $_.macs and -uuid
# against $_.inventory.sysuuid in that list, so on 1.6 both returned $false for
# hosts that exist, and callers that used the result (`$false.id`) went on with
# host id 0. Older servers send macs and inventory in the list, and must keep
# being matched from the list without extra calls.
#
# Invoke-FogApi is mocked rather than Get-FogObject: -coreObject is a dynamic
# parameter, which a Pester mock cannot reproduce.
#

BeforeAll {
    # Another test file can leave a second copy loaded, and Mock refuses to pick one.
    Get-Module FogApi | Remove-Module -Force
    Import-Module (Join-Path $PSScriptRoot '..' 'FogApi' 'FogApi.psd1') -Force
}

Describe 'Get-FogHost lookup by mac and uuid' {

    BeforeEach {
        Mock -ModuleName FogApi Get-FogVersion { '1.6.0' }
    }

    Context 'FOG 1.6: the host list has no macs or inventory' {
        BeforeEach {
            Mock -ModuleName FogApi Get-FogHosts {
                @(
                    [PSCustomObject]@{ id = 1; name = 'Other'; primac = 'aa:aa:aa:aa:aa:aa' }
                    [PSCustomObject]@{ id = 42; name = 'MeowMachine'; primac = '00:11:22:33:44:55' }
                )
            }
            # The filtered routes return every row on purpose: a server that ignores the
            # path filter does that, so Get-FogHost must match the rows itself.
            Mock -ModuleName FogApi Invoke-FogApi {
                switch -regex ($uriPath) {
                    '^macaddressassociation/list/' {
                        [PSCustomObject]@{ data = @(
                            [PSCustomObject]@{ id = 10; hostID = '42'; mac = '00:11:22:33:44:55'; primary = '1' }
                            [PSCustomObject]@{ id = 11; hostID = '42'; mac = '01:23:45:67:89:99'; primary = '0' }
                            [PSCustomObject]@{ id = 12; hostID = '1'; mac = 'aa:aa:aa:aa:aa:aa'; primary = '1' }
                        ) }
                    }
                    '^inventory/list/' {
                        [PSCustomObject]@{ data = @(
                            [PSCustomObject]@{ id = 5; hostID = '42'; sysuuid = 'AAAA-BBBB' }
                            [PSCustomObject]@{ id = 6; hostID = '1'; sysuuid = 'CCCC-DDDD' }
                        ) }
                    }
                    '^host/(\d+)$' {
                        [PSCustomObject]@{ id = $Matches[1]; name = "host$($Matches[1])"; ADOU = "OU=host$($Matches[1])" }
                    }
                    default { throw "unexpected uri $uriPath" }
                }
            }
        }

        It 'finds a host by its primary mac' {
            $h = Get-FogHost -macAddr '00:11:22:33:44:55'
            $h.id | Should -Be '42'
            $h.ADOU | Should -Be 'OU=host42'
        }

        It 'finds a host by a secondary mac' {
            (Get-FogHost -macAddr '01:23:45:67:89:99').id | Should -Be '42'
        }

        It 'accepts a dash separated, upper case mac' {
            (Get-FogHost -macAddr '00-11-22-33-44-55').id | Should -Be '42'
        }

        It 'asks the server to filter the association table' {
            Get-FogHost -macAddr '00:11:22:33:44:55' | Out-Null
            Should -Invoke Invoke-FogApi -ModuleName FogApi -Times 1 -ParameterFilter {
                $uriPath -eq 'macaddressassociation/list/mac=00%3A11%3A22%3A33%3A44%3A55'
            }
        }

        It 'finds a host by uuid' {
            (Get-FogHost -uuid 'AAAA-BBBB').id | Should -Be '42'
        }

        It 'still returns $false for a mac no host has' {
            Get-FogHost -macAddr 'de:ad:be:ef:00:00' | Should -Be $false
        }

        It 'still returns $false for a uuid no host has' {
            Get-FogHost -uuid 'NOPE' | Should -Be $false
        }

        It 'still finds a host by name from the list, without the fallback' {
            (Get-FogHost -hostName 'MeowMachine').id | Should -Be '42'
            Should -Invoke Invoke-FogApi -ModuleName FogApi -Times 0 -ParameterFilter {
                $uriPath -match '^(macaddressassociation|inventory)'
            }
        }
    }

    Context 'A server that refuses the filtered path' {
        BeforeEach {
            Mock -ModuleName FogApi Get-FogHosts { @([PSCustomObject]@{ id = 42; name = 'MeowMachine' }) }
            Mock -ModuleName FogApi Invoke-FogApi {
                switch -regex ($uriPath) {
                    '/list/[^?]' { throw 'Response status code does not indicate success: 404 (Not Found).' }
                    # The whole table, unpaged (master) or paged (dev).
                    '^macaddressassociation(/list)?(\?.*)?$' {
                        [PSCustomObject]@{ data = @([PSCustomObject]@{ hostID = '42'; mac = '00:11:22:33:44:55' }) }
                    }
                    '^host/(\d+)$' { [PSCustomObject]@{ id = $Matches[1]; ADOU = '' } }
                    default { throw "unexpected uri $uriPath" }
                }
            }
        }

        It 'reads the whole table instead' {
            (Get-FogHost -macAddr '00:11:22:33:44:55').id | Should -Be '42'
        }
    }

    Context 'Older servers: the host list carries macs and inventory' {
        BeforeEach {
            Mock -ModuleName FogApi Get-FogHosts {
                @(
                    [PSCustomObject]@{ id = 1; name = 'Other'; macs = @('aa:aa:aa:aa:aa:aa'); inventory = [PSCustomObject]@{ sysuuid = 'CCCC-DDDD' }; ADOU = '' }
                    [PSCustomObject]@{ id = 42; name = 'MeowMachine'; macs = @('00:11:22:33:44:55'); inventory = [PSCustomObject]@{ sysuuid = 'AAAA-BBBB' }; ADOU = 'OU=list' }
                )
            }
            Mock -ModuleName FogApi Invoke-FogApi { throw "no server call expected, got $uriPath" }
        }

        It 'matches a mac from the list with no extra calls' {
            (Get-FogHost -macAddr '00:11:22:33:44:55').id | Should -Be 42
            Should -Invoke Invoke-FogApi -ModuleName FogApi -Times 0
        }

        It 'matches a uuid from the list with no extra calls' {
            (Get-FogHost -uuid 'AAAA-BBBB').id | Should -Be 42
            Should -Invoke Invoke-FogApi -ModuleName FogApi -Times 0
        }
    }
}