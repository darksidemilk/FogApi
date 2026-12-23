function Test-FogWebhook {
    <#
    .SYNOPSIS
    Sends a test event to a webhook.

    .DESCRIPTION
    Queues one webhook.test delivery for this webhook and returns at once. The server
    sends it on its next pass, so the answer does not say that the endpoint got it.

    The id in the answer is the id of the delivery. Send-FogWebhookDelivery takes it.

    .PARAMETER id
    The id of the webhook. Accepts an id or an object with an id property, and binds from the pipeline.

    .EXAMPLE
    Test-FogWebhook -id 1

    Queues a test event for webhook 1.

    Expected output:
    { "id": 12, "state": "pending" }

    .NOTES
    Calls POST /webhook/{id}/test. Requires the 'webhook.edit' permission.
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
        if (-not $PSCmdlet.ShouldProcess("webhook $objectId", 'Send a test event')) { return; }
        Write-Verbose "sending a test event to fog webhook $objectId";
        return Invoke-FogApi -uriPath "webhook/$objectId/test" -Method POST -Verbose:$false -Debug:$false;
    }

}
