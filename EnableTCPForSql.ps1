$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" #-SearchBase "OU=Computers,OU=your_ou,DC=mydomain,DC=local" 
$computers = $computers | select -ExpandProperty Name | Sort-Object {Get-Random}

$computers.Count
#$creds = Get-Credential

Invoke-Command -ComputerName $computers -ScriptBlock {
        hostname

    [System.Reflection.Assembly]::LoadWithPartialName('Microsoft.SqlServer.SqlWmiManagement') | Out-Null
    [System.Reflection.Assembly]::LoadWithPartialName('Microsoft.SqlServer.SMO') | out-null

    $wmi = New-Object 'Microsoft.SqlServer.Management.Smo.Wmi.ManagedComputer' localhost

    $tcp = $wmi.ServerInstances['SQLEXPRESS'].ServerProtocols['Tcp']
    $tcp.IsEnabled = $true  
    $tcp.Alter()  

    $s = new-object('Microsoft.SqlServer.Management.Smo.Server') '.\sqlexpress'
    $s.Settings.LoginMode = [Microsoft.SqlServer.Management.SMO.ServerLoginMode]::Mixed
    $s.Alter()
    

    # You need to restart SQL Server for the change to persist
    # -Force takes care of any dependent services, like SQL Agent.
    # Note: if the instance is named, replace MSSQLSERVER with MSSQL$ followed by
    # the name of the instance (e.g. MSSQL$MYINSTANCE)

    Restart-Service -Name "MSSQL`$SQLEXPRESS" -Force
    Get-Service SQLBrowser | Set-Service -StartupType Automatic -PassThru | Start-Service
    

    } #| select PSComputerName,Version
