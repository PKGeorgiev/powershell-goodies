$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*)(!operatingsystemversion=*19044*))" 
$computers = $computers | select -ExpandProperty Name | Sort-Object {Get-Random}




Invoke-Command -ComputerName $computers -ErrorAction SilentlyContinue -ScriptBlock {
    #hostname

    if (Get-Process setuphost -ErrorAction SilentlyContinue) {
        "{0}: Installation" -f $env:COMPUTERNAME
    } else {
        "{0}: {1}" -f $env:COMPUTERNAME, (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").ReleaseId
    }

}


#. C:\Users\Admin\Documents\Get-PendingReboot.ps1
#Get-PendingReboot $computers | ? { $_.RebootPending -eq $true } | select -expand Computer

<#
foreach($pc in $computers) {
    
    #psexec \\$pc -i usoclient StartInteractiveScan
    if (Get-Process setuphost -ComputerName $pc -ErrorAction SilentlyContinue) {
        "{0}: Installation" -f $pc
    } else {
        "{0}: FREE" -f $pc
    }
}
#>