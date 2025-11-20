$computers = Get-ADComputer `
    -LDAPFilter "(&(objectCategory=Computer)(|(name=SL*)(name=sd*)(name=*)))" |` 
    select -ExpandProperty Name | Sort-Object {Get-Random}

$creds = Get-Credential

Invoke-Command -ComputerName $computers -Credential $creds -ErrorAction SilentlyContinue -ScriptBlock {
    Get-WinEvent -LogName "Microsoft-Windows-AppLocker/EXE and DLL" `
        | Where { $_.ID -eq 8004 } | select MachineName,TimeCreated,UserId,Message | ? { $_.Message -inotlike "*SWREPORTER*" }
} | ft