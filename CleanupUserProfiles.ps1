$comps = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | `
    select -ExpandProperty DNSHostName | Sort-Object { Get-Random }

Invoke-Command -ComputerName $comps -ScriptBlock {
    $pc = $env:computername
    Write-Output ("{0}: Removing profiles..." -f $pc)
    
    $profiles = Get-CimInstance win32_userprofile #| `
        #? { $_.SID -ilike "DOMAIN_SID_HERE*" -and $_.Loaded -eq $false }
    
    Write-Output ("{0}: Found {1} profiles..." -f $pc, $profiles.Count)

    foreach($profile in $profiles) {
        Write-Output ("{0}: Processing {1}" -f $pc, $profile.LocalPath)
        Write-Output ("{0}: SID = {1}" -f $pc, $profile.SID)

        if ($profile.SID -ilike "DOMAIN_SID_HERE*") {
            Write-Output ("{0}: Loaded = {1}" -f $pc, $profile.Loaded)
            if ($profile.Loaded -eq $false) {    
                $profile | Remove-CimInstance
                Write-Output ("{0}: Removed {1}" -f $pc, $profile.LocalPath)
            } else {
                Write-Output ("{0}: SKIPPED! {1} Loaded => {2}" -f $pc, $profile.LocalPath, $profile.Loaded)
            }
        } else {
            Write-Output ("{0}: SKIPPED! {1} => {2}" -f $pc, $profile.LocalPath, $profile.SID)
        }
    }

    Write-Output ("{0}: Done!" -f $pc)
}