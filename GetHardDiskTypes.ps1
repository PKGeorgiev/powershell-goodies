workflow Test-WFConnection {

  param(

    [string[]]$Computers

  )

  foreach -parallel ($computer in $computers) {
    #write-output ("Testing: {0}" -f $computer)
    if (Test-Connection $computer -Count 1 -ErrorAction SilentlyContinue)
    {
        [PSCustomObject]@{ 
                Computername = $computer
                #IPAddress = $res.RemoteAddress
                Online = $true
            }
    } else {
        [PSCustomObject]@{ 
                Computername = $computer
                #IPAddress = $res.RemoteAddress
                Online = $false
            }    
    }
    <#$res = Test-NetConnection -ComputerName $computer
    [PSCustomObject]@{ 
        Computername = $res.ComputerName
        IPAddress = $res.RemoteAddress
        Online = $res.PingSucceeded
    }#>
  }
}


$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty DNSHostName

$statuses = Test-WFConnection -Computers $computers | ? { $_.Online -eq $true } | select ComputerName #| sort -Property Computername

$statuses = $statuses | select -ExpandProperty ComputerName

$disks = Invoke-Command -ComputerName $statuses { Get-PhysicalDisk }  | Select-Object PSComputerName, SerialNumber,FriendlyName, MediaType
$disks | ConvertTo-Csv