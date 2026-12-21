#
# Tests for Set-FogServerSettings and the optional fogBearerToken setting.
# Mocks the settings file location, the settings read, the file security call
# and Start-Process (the editor), so nothing touches the real settings file.
#
# Accepts the same container Data as the other files under Tests/ (see
# Invoke-FogApiTests.ps1) even though it doesn't use them.
param(
    [switch]$RealServer,
    [string[]]$Function,
    [string]$CoverageReportPath
)

BeforeAll {
    $moduleManifest = Join-Path $PSScriptRoot '..' 'FogApi' 'FogApi.psd1'
    Import-Module $moduleManifest -Force
}

Describe 'Set-FogServerSettings bearer token' {
    BeforeEach {
        $script:SettingsPath = Join-Path ([System.IO.Path]::GetTempPath()) ("fogapi-settings-{0}.json" -f [guid]::NewGuid())
        $script:TestBearer = 'fog_secretbearervalue0123456789'
        # A fresh settings file: the template, with its placeholder help text for the legacy tokens
        Copy-Item -Path (Join-Path $PSScriptRoot '..' 'FogApi' 'lib' 'settings.json') -Destination $script:SettingsPath
        Mock -ModuleName FogApi Get-FogServerSettingsFile { $script:SettingsPath }
        Mock -ModuleName FogApi Get-FogServerSettings { Get-Content -Raw $script:SettingsPath | ConvertFrom-Json }
        Mock -ModuleName FogApi Set-FogServerSettingsFileSecurity { }
        Mock -ModuleName FogApi Start-Process { }
        Mock -ModuleName FogApi Start-Sleep { }
    }

    AfterEach {
        Remove-Item -Path $script:SettingsPath -Force -ErrorAction SilentlyContinue
    }

    It 'saves a bearer token and server on a fresh placeholder file without opening the editor' {
        Set-FogServerSettings -fogBearerToken $script:TestBearer -fogServer 'https://fog-server' | Out-Null

        Should -Invoke -ModuleName FogApi Start-Process -Times 0 -Exactly
        $saved = Get-Content -Raw $script:SettingsPath | ConvertFrom-Json
        $saved.fogBearerToken | Should -Be $script:TestBearer
        $saved.fogServer | Should -Be 'https://fog-server'
    }

    It 'still opens the editor on a fresh placeholder file when no bearer token is given' {
        Set-FogServerSettings -fogServer 'https://fog-server' | Out-Null

        Should -Invoke -ModuleName FogApi Start-Process -Times 1 -Exactly
    }

    It 'keeps the bearer token when only the server is changed' {
        Set-FogServerSettings -fogBearerToken $script:TestBearer -fogServer 'https://fog-server' | Out-Null

        Set-FogServerSettings -fogServer 'https://other-server' | Out-Null

        $saved = Get-Content -Raw $script:SettingsPath | ConvertFrom-Json
        $saved.fogBearerToken | Should -Be $script:TestBearer
        $saved.fogServer | Should -Be 'https://other-server'
    }

    It 'never writes a token value to the verbose stream' {
        $legacyApi = 'legacyapitokenvalue111'
        $legacyUser = 'legacyusertokenvalue222'
        $first = Set-FogServerSettings -fogApiToken $legacyApi -fogUserToken $legacyUser -fogBearerToken $script:TestBearer -fogServer 'https://fog-server' -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }

        # A second call reads the saved tokens back and logs the "keeping old value" lines
        $verbose = Set-FogServerSettings -fogServer 'https://other-server' -Verbose 4>&1 | Where-Object { $_ -is [System.Management.Automation.VerboseRecord] } | ForEach-Object { $_.Message }

        $all = ($verbose + $first) -join "`n"
        $all | Should -Not -BeNullOrEmpty
        $all | Should -Not -Match ([regex]::Escape($script:TestBearer))
        $all | Should -Not -Match ([regex]::Escape($legacyApi))
        $all | Should -Not -Match ([regex]::Escape($legacyUser))
    }
}
