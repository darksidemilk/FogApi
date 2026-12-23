function Send-FogWebhookDelivery {
    <#
    .SYNOPSIS
    Sends a webhook delivery again.

    .DESCRIPTION
    Puts a delivery that is dead or already delivered back in the queue with 0
    attempts. The server sends it on its next pass.

    .PARAMETER id
    The id of the delivery, not of the webhook. Accepts an id or an object with an id property, and binds from the pipeline.

    .EXAMPLE
    Send-FogWebhookDelivery -id 12

    Sends delivery 12 again.

    Expected output:
    { "id": 12, "state": "pending" }

    .NOTES
    Calls POST /webhook/delivery/{id}/redeliver. Requires the 'webhook.edit' permission.
    FOG 1.5 does not serve this operation. A later release that does not have it answers 404.
    #>

    [CmdletBinding(SupportsShouldProcess=$true)]
    param (
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$true)]
        [Alias('IDofObject')]
        [Object]$id
    )

    process {
        $objectId = if ($id -is [System.Management.Automation.PSObject] -and $id.PSObject.Properties.Name -contains 'id') { $id.id } else { $id };
        if (-not $PSCmdlet.ShouldProcess("webhook delivery $objectId", 'Send again')) { return; }
        Write-Verbose "sending fog webhook delivery $objectId again";
        return Invoke-FogApi -uriPath "webhook/delivery/$objectId/redeliver" -Method POST -Verbose:$false -Debug:$false;
    }

}
