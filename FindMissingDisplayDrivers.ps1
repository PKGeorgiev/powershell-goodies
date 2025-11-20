$computers = Get-ADComputer -Filter { name -like "*" } | Select -ExpandProperty Name
 
$computerVideo = Get-WmiObject Win32_VideoController  -ComputerName $computers

$computerVideo | where { $_.Name -eq "Microsoft Basic Display Adapter" } | select -expand "SystemName" | sort