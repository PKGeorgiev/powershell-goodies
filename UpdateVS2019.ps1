#$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName

Invoke-Command -ThrottleLimit 8 -ComputerName $computers -Credential $creds -Authentication Credssp -ErrorAction SilentlyContinue  -ScriptBlock  {
    Write-Output ("{0}: Upgrading installer" -f $($env:computername))

    \\file_aerver\vs2019express\layout\update.cmd | out-null
    
    Write-Output ("{0}: Done!" -f $($env:computername))
}