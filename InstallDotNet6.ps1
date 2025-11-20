#$creds = Get-Credential

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

Invoke-Command -ThrottleLimit 64 -ComputerName $computers -ErrorAction SilentlyContinue -Credential $creds -Authentication Credssp  -ScriptBlock  {
    if ((Test-Path 'C:\Program Files\dotnet\sdk\6.0.201\') -eq $false) {
        Write-Output ("{0}: Installing .NET6" -f $($env:computername))
        . "\\file_server\share$\Software\Microsoft\DotNet\install.cmd" | Out-Null    

        Write-Output ("{0}: Done!" -f $($env:computername))
    } else {
        Write-Output ("{0}: Skipped!" -f $($env:computername))
    }
}