function Find-FogHostIdInTable {
    <#
    .SYNOPSIS
    Returns the host ids of the rows in a FOG table whose field equals a value.

    .DESCRIPTION
    Used by Get-FogHost to find a host by mac or uuid when the host list does not carry
    macs or inventory, which is the case on FOG 1.6. It asks for the rows with FOG's
    column filter as a trailing path segment (class/list/field=value), so the server
    returns only the matching rows instead of the whole table. If the server refuses that
    path, it reads the whole table. The rows are always matched here as well, so a server
    that ignores the filter still gives the right answer.

    .PARAMETER class
    The FOG class to read, such as macaddressassociation or inventory.

    .PARAMETER field
    The column to match, such as mac or sysuuid.

    .PARAMETER value
    The value the column must equal. Compared case-insensitively.

    .EXAMPLE
    Find-FogHostIdInTable -class macaddressassociation -field mac -value '00:11:22:33:44:55'

    Returns the id of every host that has that mac address, as strings.
    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory)][string]$class,
        [Parameter(Mandatory)][string]$field,
        [Parameter(Mandatory)][string]$value
    )
    process {
        $rows = $null;
        try {
            $result = Invoke-FogApi -uriPath "$class/list/$field=$([uri]::EscapeDataString($value))" -Method GET -ea Stop;
            #an empty filtered result is a real answer, so test for the property rather than its value
            $prop = if ($result.PSObject.Properties['data']) { 'data' } else { "$($class)s" };
            if ($result.PSObject.Properties[$prop]) { $rows = @($result.$prop); }
        } catch {
            Write-Verbose "Filtered $class lookup failed, reading the whole table instead: $($_.Exception.Message)";
        }
        if ($null -eq $rows) {
            $rows = (Get-FogObject -type object -coreObject $class).data;
        }
        $ids = $rows | Where-Object { $null -ne $_ -and "$($_.$field)" -eq $value } | ForEach-Object { "$($_.hostID)" };
        return ($ids | Where-Object { $_ } | Select-Object -Unique);
    }
}