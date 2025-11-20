
$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName

$spaces = Invoke-Command -ComputerName $computers {Get-PSDrive C}  `
    | Select-Object PSComputerName,Size,@{n="UsedGb";e={[Math]::Round($_.Used / 1GB)}},@{n="FreeGb";e={[Math]::Round($_.Free / 1GB)}} -ErrorAction SilentlyContinue

$spaces | Sort-Object FreeGb | ? { $_.PSComputername -ilike "*" }