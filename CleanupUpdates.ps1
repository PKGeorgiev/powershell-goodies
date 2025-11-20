$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock  {
    Write-Output ("{0}: Running..." -f $($env:computername))
    dism /online /Cleanup-Image /StartComponentCleanup | out-null
    Write-Output ("{0}: Done!" -f $($env:computername))
}