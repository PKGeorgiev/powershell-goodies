$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))"
$computers = $computers | select -ExpandProperty Name | Sort-Object {Get-Random}

#$creds = Get-Credential

Invoke-Command -ComputerName $computers -ScriptBlock {
    hostname

    #dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart #| Out-Null
    #wsl --install
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart -All -OutVariable results | Out-Null

    if ($results.RestartNeeded -eq $true) {
        "Restarting {0}" -f $env:COMPUTERNAME
        Restart-Computer -Force
    }

    } #| select PSComputerName,Version
