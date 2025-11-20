#$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

#$computers = "sl006.coding.local"

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock  {
    Write-Output ("{0}: Installing..." -f $($env:computername))

    . "\\file_server\share$\Software\Microsoft\SQL\SQL Server Express\uninstall.localdb.cmd"
    . "\\file_server\share$\Software\Microsoft\SQL\SQL Server Express\install.localdb.cmd"

    Write-Output ("{0}: Done!" -f $($env:computername))
}