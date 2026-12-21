function Set-FogServerSettings {
<#
.SYNOPSIS
Set fog server settings

.DESCRIPTION
Set the apitokens and server settings for api calls with this module
the settings are stored in a json file in the current users roaming appdata ($home/APPDATA/Roaming/FogApi)
In linux and mac machines The appdata/roaming folder will be created in the user's home folder
this is to keep it locked down and inaccessible to standard users
and keeps the settings from being overwritten when updating the module

.PARAMETER fogApiToken
fog API token is found at https://fog-server/fog/management/index.php?node=about&sub=settings under API System
Copy the token exactly as displayed in the web ui; it is shown base64-encoded and that is the form the fog api expects in the request header
(the server base64-decodes it before comparing). Do not use the raw token value from the fog database, it will fail with a 403.

.PARAMETER fogUserToken
your fog user api token found in the user settings https://fog-server/fog/management/index.php?node=user&sub=list select your api enabled used and view the api tab
Copy this token exactly as displayed in the web ui too; like the api token it is shown base64-encoded, which is the form the api expects.

.PARAMETER fogBearerToken
Optional. A fog_ API token to sign in with instead of the fogApiToken and fogUserToken pair.
Create one in the fog web ui at FOG Configuration > API Tokens (FOG 1.6.0 and newer, index.php?node=about&sub=apitokens). From FOG 1.8.1 the page is also at index.php?node=apitokens.
Copy the token exactly as shown, it starts with fog_ and is only shown once.
When this is set, Invoke-FogApi sends an Authorization: Bearer header and does not send the fog-api-token and fog-user-token headers.
When it is not set, the two legacy headers are sent as before.
FOG 1.9 deprecates the legacy header pair, and the FOG setting FOG_API_REFUSE_LEGACY_AUTH can make a server refuse it.
Use https with a bearer token, a server refuses a bearer token on /fog/api/v1/ over plain http unless FOG_API_ALLOW_HTTP is on.
To go back to the legacy headers, set fogBearerToken to an empty string in the settings file.

.PARAMETER fogServer
your fog server hostname or ip address to be used for created the url used in api calls default is fog-server or fogServer
You can enforce the use of http or https in api calls by specifying the servername as https://fogserver or http://fogserver,
you can also use Enable-FogApiHTTPS or Disable-FogApiHTTPS later to enable or disable https in the api calls.
If you specify the hostname or ip without http or https, it will default to prepending http:// for you.

.PARAMETER interactive
switch to make setting these an interactive process, if you set no values this is the default
Warning, this can have issues in linux, especially when working in a remote shell, the paste into read-host can behave odd.

.EXAMPLE
Set-FogServerSettings -fogapiToken "12345abcdefg" -fogUserToken "abcdefg12345" -fogServer "fog"

This will set the current users FogApi/settings.json file to have the given api tokens and set it to use 
"fog" as the server name for the uri in all api calls. These are of course example tokens and the actual tokens are much longer.

.EXAMPLE
Set-FogServerSettings -fogBearerToken "fog_abcdef0123456789" -fogServer "https://fog-server"

This will make the module sign in with an Authorization: Bearer header using the fog_ token instead of the fog-api-token and fog-user-token headers. The example token is shortened, a real one is much longer.

.EXAMPLE
Set-FogServerSettings -interactive

This will prompt you for each setting and allow you to paste in the values for each setting, if you have issues with pasting into the prompts in linux, try again without -interactive and paste into each param. i.e. `Set-FogServerSettings -fogapiToken '12345abcdefg' -fogUserToken 'abcdefg12345' -fogServer 'fog'`

#>

    [CmdletBinding(DefaultParameterSetName='prompt')]
    param (
        [parameter(ParameterSetName='default')]
        [string]$fogApiToken,
        [parameter(ParameterSetName='default')]
        [string]$fogUserToken,
        [parameter(ParameterSetName='default')]
        [string]$fogServer,
        [parameter(ParameterSetName='default')]
        [string]$fogBearerToken,
        [parameter(ParameterSetName='prompt')]
        [switch]$interactive
    )

    process {
        $settingsFile = Get-FogServerSettingsFile;
        $ServerSettings = Get-FogServerSettings;
        # Token values are never written to the verbose stream, only whether each one is set
        $tokenState = { param($value) if (Test-StringNotNullOrEmpty -str $value) { 'set' } else { 'not set' } };
        Write-Verbose "Current/old Settings are fogServer $($ServerSettings.fogServer), fogApiToken $(& $tokenState $ServerSettings.fogApiToken), fogUserToken $(& $tokenState $ServerSettings.fogUserToken), fogBearerToken $(& $tokenState $ServerSettings.fogBearerToken)";
        # The bearer token is optional and older settings files do not have it, so it is kept apart from the required settings
        $currentBearerToken = $ServerSettings.fogBearerToken;
        if (Test-StringNotNullOrEmpty -str $fogBearerToken) {
            $currentBearerToken = $fogBearerToken;
        }
        $initialSettings = Get-content -raw (Join-Path $script:lib 'settings.json') | ConvertFrom-Json
        $helpTxt = @{
            fogApiToken = $initialSettings.fogApiToken; # "fog API token found at http://fog-server/fog/management/index.php?node=about&sub=settings under API System";
            fogUserToken = $initialSettings.fogUserToken; # "your fog user api token found in the user settings http://fog-server/fog/management/index.php?node=user&sub=list select your api enabled used and view the api tab";
            fogServer = $initialSettings.fogServer; # "your fog server hostname or ip address to be used for created the url used in api calls default is fog-server or fogServer, to enforce http/https input this as https://fogserver or http://fogserver, you can also use Enable-FogApiHTTPS later";
        }
        if (Test-StringNotNullOrEmpty -str $fogServer) {
            if (($fogServer -notlike "http://*") -and ($fogServer -notlike "https://*")) {
                Write-Verbose "raw server name $fogServer does not start with http:// or https://, prepending http:// to the server name, use enable-fogapihttps to enforce https in api calls later if desired";
                $fogServer = "http://$fogServer";
            }
        }
        if($interactive -or $PSCmdlet.ParameterSetName -eq 'prompt') {
            if ($IsLinux -or $IsMacOS) {
                Write-Warning "If you have issues with pasting your apikeys into these prompts (issue with read-host in some linux instances of pwsh), try again without -interactive and paste into each param. i.e. `Set-FogServerSettings -fogapiToken '12345abcdefg' -fogUserToken 'abcdefg12345' -fogServer 'fog'"
            }
            ($serverSettings.psobject.properties).Name | Where-Object { $_ -ne 'fogBearerToken' } | ForEach-Object {
                $var = (Get-Variable -Name $_);
                if ($null -eq $var.Value -OR $var.Value -eq "") {
                    Set-Variable -name $var.Name -Value (Read-Host -Prompt "help message: $($helpTxt.($_))`nEnter the $($var.name)");
                }    
            }
            $serverSettings = @{
                fogApiToken = $fogApiToken;
                fogUserToken = $fogUserToken;
                fogServer = $fogServer;
                fogBearerToken = $currentBearerToken;
            }
            $serverSettings | ConvertTo-Json | Out-File -FilePath $settingsFile -Encoding oem -Force;
        } elseif( #if all params are passed and not null create new settings object
            (Test-StringNotNullOrEmpty -str $fogApiToken) -AND
            (Test-StringNotNullOrEmpty -str $fogUserToken) -AND
            (Test-StringNotNullOrEmpty -str $fogServer)
        ) {
            Write-Verbose "All parameters present, creating new settings object";
            $serverSettings = @{
                fogApiToken = $fogApiToken;
                fogUserToken = $fogUserToken;
                fogServer = $fogServer;
                fogBearerToken = $currentBearerToken;
            }
        } else {
            #check for some setting being passed but not all and set them individually
            if ((Test-StringNotNullOrEmpty -str $fogApiToken)) {
                $ServerSettings.fogApiToken = $fogApiToken;
            } else {
                Write-Verbose "fogapitoken not given, keeping old value, it is $(& $tokenState $ServerSettings.fogApiToken)";
            }
            if ((Test-StringNotNullOrEmpty -str $fogUserToken)) {
                $ServerSettings.fogUserToken = $fogUserToken;
            } else {
                Write-Verbose "fogusertoken not given, keeping old value, it is $(& $tokenState $ServerSettings.fogUserToken)";
            }
            if ((Test-StringNotNullOrEmpty -str $fogServer)) {
                $ServerSettings.fogServer = $fogServer;
            } else {
                Write-Verbose "fogserver not given, keeping old value of $($ServerSettings.fogServer)";
            }
            if ((Test-StringNotNullOrEmpty -str $fogBearerToken)) {
                # Add-Member -Force because a settings file made before this setting existed has no such property
                $ServerSettings | Add-Member -NotePropertyName fogBearerToken -NotePropertyValue $fogBearerToken -Force;
            } else {
                Write-Verbose "fogbearertoken not given, keeping the old value";
            }
            # $serverSettings | ConvertTo-Json | Out-File -FilePath $settingsFile -Encoding oem -Force;
        }
        # If given params are null just pulls from settings file
        # If they are not null sets the object to passed value
        
        

        Write-Verbose "making sure all settings are set";
        # A bearer token replaces the legacy pair, so the pair is only required when there is no bearer token
        $hasBearerToken = Test-StringNotNullOrEmpty -str $ServerSettings.fogBearerToken;
        if ( (!$hasBearerToken -AND ($ServerSettings.fogApiToken -eq $helpTxt.fogApiToken -or $ServerSettings.fogApiToken -match " ")) -OR
            (!$hasBearerToken -AND ($ServerSettings.fogUserToken -eq $helpTxt.fogUserToken -or $ServerSettings.fogUserToken -match " ")) -OR
            ($ServerSettings.fogServer -eq $helpTxt.fogServer -or $ServerSettings.fogServer -match " ") -or
            ($ServerSettings.fogBearerToken -match " ") -OR
            (!$hasBearerToken -AND !(Test-StringNotNullOrEmpty -str $ServerSettings.fogApiToken)) -OR
            (!$hasBearerToken -AND !(Test-StringNotNullOrEmpty -str $ServerSettings.fogUserToken)) -OR
            !(Test-StringNotNullOrEmpty -str $ServerSettings.fogServer)
        ) {
            Write-Host -BackgroundColor Yellow -ForegroundColor Red -Object "a fog setting is either null, still set to its default help text, or contains whitespace, opening the settings file for you to set the settings manually";
            Write-Host -BackgroundColor Yellow -ForegroundColor Red -Object "This script will close after opening settings in notepad, please re-run command after updating settings file";
            if ($isLinux) {
                if (Get-Command vi) {
                    $editor = 'vi';
                } else {
                    $editor = 'nano';
                }
            }
            elseif($IsMacOS) {
                $editor = 'TextEdit';
            }
            else {
                if ((Get-Command 'code.cmd' -ea 0)) {
                    $editor = 'code.cmd';
                } else {
                    $editor = 'notepad.exe';
                }
            }
            if ($IsLinux -or $IsMacOS) {
                #wait to open the editor until the user has a chance to read the warning
                "Editor $editor will open in 5 seconds, please read the warning above before editing the settings file" | out-host;
                "Tip: use the insert key to enter insert mode if using vi then 'esc' then ':wq' to save and exit in vi, or 'ctrl+x' then 'y' to save and exit in nano" | out-host;
                start-sleep -Seconds 5;
            }
            return Start-Process -FilePath $editor -ArgumentList "$SettingsFile" -NoNewWindow -PassThru -Wait;
        }
        Write-Verbose "Writing new Settings";
        $serverSettings | ConvertTo-Json | Out-File -FilePath $settingsFile -Encoding oem -Force;
        Write-Verbose "ensuring security is set"
        $sec = Set-FogServerSettingsFileSecurity $settingsFile;
        Write-Verbose "Security settings applied:$($sec | Out-String)"
        return (Get-Content $settingsFile | ConvertFrom-Json);
    }

}
