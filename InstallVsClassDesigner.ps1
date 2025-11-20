#$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock  {
    Write-Output ("{0}: Installing VS Class designer" -f $($env:computername))

    \\file_server\vs2019express\layout\installClassDesigner.cmd | out-null
    

    Write-Output ("{0}: Done!" -f $($env:computername))
}