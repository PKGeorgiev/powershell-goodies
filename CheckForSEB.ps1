$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName
$creds = Get-Credential

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock  {
    if (-not (Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | ? { $_.DisplayName -ilike "*Safe Exam Browser*"})) {
        Write-Output ("{0}: MISSING!" -f $($env:computername))

    } else {
        $ver = Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\* | ? { $_.DisplayName -ilike "*Safe Exam Browser*"}
        Write-Output ("{0}: {1}" -f $($env:computername), $ver.DisplayVersion)
    }

} -ArgumentList $localInstFolder, $sourceFolder | Sort-Object