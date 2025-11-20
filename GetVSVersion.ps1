$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))"  | select -ExpandProperty Name #| Sort-Object

Get-CimInstance -Query "SELECT * FROM MSFT_VSInstance" -ComputerName $computers -ErrorAction SilentlyContinue | `
    SELECT PSComputerName,Version | sort -Property Version,PSComputerName

