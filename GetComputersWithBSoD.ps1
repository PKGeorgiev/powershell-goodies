$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)((name=*)))" `
    | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

Invoke-Command -ComputerName $computers -ThrottleLimit 64 -ErrorAction SilentlyContinue -ScriptBlock {
    #hostname

    if (Test-Path -Path "c:\windows\minidump" -ErrorAction SilentlyContinue) {
        $dumpCount = dir "c:\windows\minidump" | measure | select -ExpandProperty Count
        "{0} - {1}" -f $env:COMPUTERNAME, $dumpCount
    
    }
}