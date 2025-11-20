$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName
#$creds = Get-Credential

$localInstFolder = "c:\install\Arduino"
$sourceFolder = "\\file_server\share$\Arduino\Software\Installations\Arduino IDE"

Invoke-Command -ComputerName $computers -Credential $creds -Authentication Credssp  -ScriptBlock  {
    if (1 -eq 1) {  #((Get-ItemProperty HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | ? { $_.DisplayName -ilike "*arduino*"})) {
        if (Test-Path $args[0]) {
            Remove-Item -Path $args[0] -Recurse -Force
        }

        Write-Output ("{0}: Copying files..." -f $($env:computername))
        Copy-Item -Path $args[1] -Destination $args[0] -Force -Recurse
    
        cd "c:\install\Arduino"
    
        Write-Output ("{0}: Installing software" -f $($env:computername))
        & .\install.cmd #| out-null   

        cd "c:\"

        Start-Sleep -Seconds 1
    
        Write-Output ("{0}: Removing files" -f $($env:computername))
        Remove-Item -Path $args[0] -Recurse -Force

    } else {
        Write-Output ("{0}: SKIPPING!" -f $($env:computername))
    }

} -ArgumentList $localInstFolder, $sourceFolder