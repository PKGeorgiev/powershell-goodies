$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(|(name=sl*)(name=gl*)(name=td*)(name=*)))" #-SearchBase "OU=Computers,OU=YOUR_OU,DC=mydomain,DC=local" 
$computers = $computers | select -ExpandProperty Name | Sort-Object { Get-Random }

#$computers
#Invoke-GPUpdate -Force -Computer $computers
#$computers | % { "shutdown -r -t 0 -f -m {0}" -f $_ }

#$creds = Get-Credential

$computers.Count
#-Credential $creds -Authentication Credssp

Invoke-Command -ComputerName $computers -ThrottleLimit 128 -ErrorAction SilentlyContinue -ScriptBlock {
    #hostname
    $pc = $env:COMPUTERNAME
        
    $regProfiles = ls 'hklm:software/microsoft/windows nt/currentversion/profilelist' 

    $exRegProfiles = @()

    foreach($regProfile in $regProfiles)
    {
      $exRegProfiles += $regProfile.getvalue('profileimagepath').ToLower() #-match 'Steven'
    }

    
    $exRegProfiles
    "!"
    $exFsProfiles = ls C:\Users  | select @{n="FullName"; e={ $_.FullName.ToLower() }} `
        | select -ExpandProperty "FullName" | ? { $_ -inotmatch "public" }

    #$exFsProfiles += "erwer"
    $needReboot = $false
    $cnt = 0;

    foreach($fsProfile in $exFsProfiles) {
        if ($exRegProfiles -inotcontains $fsProfile) {
            $needReboot = $true
            $cnt++
          "{0}: EXTRA: {1}" -f $pc,$fsProfile          
          Invoke-Expression -Command:"icacls \\?\$fsProfile /grant administrators:'(D,WDAC)' /T" #| Out-Null          
          "{1}: Removing: {1}" -f $pc,$fsProfile 
          cmd /c rd /q /s ("\\?\{0}" -f $fsProfile)
          #\\fileserver\share$\Software\Microsoft\SysinternalsSuite\movefile.exe -accepteula /nobanner $fsProfile "`"`"" | Out-Null
        }
    }

    
    "{0}: $cnt" -f $env:COMPUTERNAME
    
    if ($needReboot) {
        "{1}: Restarting" -f $pc,$fsProfile 
        #shutdown -r -t 6 -f
    }

    } #| select PSComputerName,Version




