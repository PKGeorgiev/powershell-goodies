#$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(|(name=*)(name=*) ) )" | select -ExpandProperty DNSHostName | Sort-Object { Get-Random }

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock {
    Write-Output ("{0}: Installing..." -f $($env:computername))

    . "\\file_server\share$\Software\Microsoft\SQL\SSMS\install.cmd"

    Write-Output ("{0}: Done!" -f $($env:computername))
}