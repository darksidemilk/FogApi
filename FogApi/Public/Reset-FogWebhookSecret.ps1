function Reset-FogWebhookSecret {
    <#
    .SYNOPSIS
    Replaces the signing secret of a webhook.

    .DESCRIPTION
    Makes a new signing secret and returns the webhook with it. The secret property
    is in this answer only. The server cannot show it again, so store it now.

    The old secret works for 24 more hours. A second reset inside the 24 hours drops
    the oldest secret.

    It asks first. Use -Confirm:$false in a script.

    .PARAMETER id
    The id of the webhook. Accepts an id or an object with an id property, and binds from the pipeline.

    .EXAMPLE
    $webhook = Reset-FogWebhookSecret -id 1 -Confirm:$false; $webhook

    Replaces the secret of webhook 1 without a question. The new secret is in $webhook.secret.

    Expected output:
    { "id": 1, "secret": "the-new-secret" }

    .NOTES
    Calls POST /webhook/{id}/rotate. Requires the 'webhook.edit' permission.
    FOG 1.5 does not serve this operation. A later release that does not have it answers 404.
    #>

    [CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
    param (
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$true)]
        [Alias('IDofObject')]
        [Object]$id
    )

    process {
        $objectId = if ($id -is [System.Management.Automation.PSObject] -and $id.PSObject.Properties.Name -contains 'id') { $id.id } else { $id };
        if (-not $PSCmdlet.ShouldProcess("webhook $objectId", 'Replace the signing secret')) { return; }
        Write-Verbose "replacing the signing secret of fog webhook $objectId";
        # Verbose and debug are off below: the debug stream would show the secret.
        return (Add-FogTypeName -InputObject (Invoke-FogApi -uriPath "webhook/$objectId/rotate" -Method POST -Verbose:$false -Debug:$false) -TypeName 'FogApi.Webhook');
    }

}
