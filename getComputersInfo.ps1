$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" `
    -SearchBase "OU=Computers,OU=your_ou,DC=mydomain,DC=local" | select -ExpandProperty Name `
    | Sort-Object { Get-Random }

Invoke-Command -ComputerName $computers -ScriptBlock {
    $cs = gwmi Win32_ComputerSystem 
    $rssi = (netsh wlan show interfaces) -Match '^\s+Signal' -Replace '^\s+Signal\s+:\s+',''
    $b = gwmi Win32_Bios
    $wifi = Get-NetAdapter -Name "Wi-Fi" -ErrorAction SilentlyContinue | select MacAddress, "LinkSpeed", InterfaceIndex
    $wifiIp = Get-NetIPAddress -ErrorAction SilentlyContinue -InterfaceIndex $wifi.InterfaceIndex -AddressFamily IPv4 | select -ExpandProperty IPAddress 
    $eth = Get-NetAdapter -Physical | ? { ($_.status -eq "Up") -and ($_.Name -ne "Wi-Fi") } | select MacAddress, ifIndex, LinkSpeed
    $ethIp = Get-NetIPAddress -ErrorAction SilentlyContinue -InterfaceIndex $eth.ifIndex -AddressFamily IPv4 | select -ExpandProperty IPAddress 
    $hdd = Get-PhysicalDisk | Select-Object PSComputerName, SerialNumber,FriendlyName, MediaType
    $hddSpaces = Get-PSDrive C | Select-Object PSComputerName,Size,@{n="UsedGb";e={[Math]::Round($_.Used / 1GB)}},@{n="FreeGb";e={[Math]::Round($_.Free / 1GB)}}
    $cpu = Get-CimInstance -ClassName Win32_Processor
    $tpm = Get-Tpm

    [pscustomobject]@{
        Name = $cs.Name
        Manufacturer = $cs.Manufacturer
        Model = $cs.Model
        RSSI = $rssi
        User = $cs.UserName
        SerialNumber = $b.SerialNumber
        BiosVersion = $b.Version
        SMBIOSBIOSVersion = $b.SMBIOSBIOSVersion
        WiFiIp = $wifiIp
        WiFiMac = $wifi.MacAddress
        WiFiSpeed = $wifi.LinkSpeed
        EthIp = $ethIp
        EthMac = $eth.MacAddress
        EthSpeed = $eth.LinkSpeed
        HddSerialNumber = $hdd.SerialNumber
        HddFriendlyName = $hdd.FriendlyName
        HddMediaType = $hdd.MediaType
        HddUsedGb = $hddSpaces.UsedGb
        HddFreeGb = $hddSpaces.FreeGb
        HddSizeGb = $hddSpaces.UsedGb + $hddSpaces.FreeGb
        CpuName = $cpu.Name
        CpuMan = $cpu.Manufacturer
        TpmPresent = $tpm.TpmPresent
        TpmReady = $tpm.TpmReady
        TpmEnabled = $tmp.TpmEnabled
        TpmActivated = $tmp.TpmActivated
    }


} | ConvertTo-Csv | Out-File -FilePath C:\Scripts\computers.csv -Append -Force