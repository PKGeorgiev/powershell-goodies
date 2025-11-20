$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName

Invoke-Command -ComputerName $computers -ErrorAction SilentlyContinue -ScriptBlock {
    hostname

    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart -OutVariable results | Out-Null

    Add-LocalGroupMember -Group "Hyper-V Administrators" -Member "domain\hv-admins" -Confirm $false
    Get-LocalGroupMember -Group "Hyper-V Administrators"

    if ($results.RestartNeeded -eq $true) {
        "Restarting {0}" -f $env:COMPUTERNAME
        Restart-Computer -Force
    }

}