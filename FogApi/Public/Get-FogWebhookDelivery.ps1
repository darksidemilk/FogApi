function Get-FogWebhookDelivery {
    <#
    .SYNOPSIS
    Gets the deliveries of a webhook, newest first.

    .DESCRIPTION
    Returns every delivery with its state (pending, delivered or dead) and its
    attempts. Every page is followed. Pipe a delivery to Send-FogWebhookDelivery to
    send it again.

    The answers of the endpoint and the error texts are there only for a user that
    has the 'webhook.edit' permission.

    .PARAMETER id
    The id of the webhook. Accepts an id or an object with an id property, and binds from the pipeline.

    .PARAMETER First
    Return at most this many deliveries.

    .PARAMETER Skip
    Skip this many deliveries before returning any.

    .EXAMPLE
    Get-FogWebhookDelivery -id 1

    Returns the deliveries of webhook 1.

    Expected output:
    [ { "id": 12, "state": "dead" } ]

    .EXAMPLE
    Get-FogWebhookDelivery -id 1 | Where-Object state -eq 'dead' | Send-FogWebhookDelivery

    Sends every dead delivery of webhook 1 again.

    Expected output:
    { "id": 12, "state": "pending" }

    .NOTES
    Calls GET /webhook/{id}/deliveries. Requires the 'webhook.view' permission.
    FOG 1.5 does not serve this operation. A later release that does not have it answers 404.
    #>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true,Position=0,ValueFromPipeline=$true,ValueFromPipelineByPropertyName=$true)]
        [Alias('IDofObject')]
        [Object]$id,
        [Parameter()]
        [int]$First,
        [Parameter()]
        [int]$Skip
    )

    process {
        $objectId = if ($id -is [System.Management.Automation.PSObject] -and $id.PSObject.Properties.Name -contains 'id') { $id.id } else { $id };
        Write-Verbose "getting the deliveries of fog webhook $objectId";
        # 500 is the largest page this route gives. Verbose and debug are off:
        # the debug stream would show what the endpoint answered.
        $result = Get-FogPagedResult -uriPath "webhook/$objectId/deliveries" -First $First -Skip $Skip -PageSize 500 -Verbose:$false -Debug:$false;
        return (Add-FogTypeName -InputObject $result.data -TypeName 'FogApi.WebhookDelivery');
    }

}
