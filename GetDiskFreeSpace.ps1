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

#$statuses = Test-WFConnection -Computers $computers | ? { $_.Online -eq $true } | select ComputerName #| sort -Property Computername

#$statuses = $statuses | select -ExpandProperty ComputerName

$spaces = Invoke-Command -ComputerName $computers {Get-PSDrive C} -ErrorAction SilentlyContinue | Select-Object PSComputerName,Size,@{n="UsedGb";e={[Math]::Round($_.Used / 1GB)}},@{n="FreeGb";e={[Math]::Round($_.Free / 1GB)}}
#$spaces | Sort-Object Size

#$disks = Invoke-Command -ComputerName $statuses { Get-PhysicalDisk }  | Select-Object PSComputerName, SerialNumber,FriendlyName, MediaType
#$disks

$spaces | sort -Property FreeGb 