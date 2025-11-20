$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)((name=*)))" `
    | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

Invoke-Command -ComputerName $computers -ErrorAction SilentlyContinue {

    Get-WinEvent -LogName "Microsoft-Windows-AppLocker/EXE and DLL" | Where { $_.ID -eq 8004 } | select MachineName, TimeCreated, Message


} | ft
