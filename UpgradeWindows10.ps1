$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*)(!operatingSystemVersion=*18362*))"  | select -ExpandProperty Name | Sort-Object

$computers.Count

Invoke-Command -ComputerName $computers -ScriptBlock {
        hostname
        $pass = "task_password"

        $taskName = 'Upgrade Windows 10'
        $taskAction = New-ScheduledTaskAction `
            -Execute '\\file_server\mdtbuildlab$\UpdateWindows10.cmd' 

        $endBoundary = (Get-Date).AddMinutes(1);

        $taskTrigger = New-ScheduledTaskTrigger -Once -At 3AM 
        $taskTrigger.EndBoundary = $endBoundary.AddDays(30).ToString('s')

        $taskSettings = New-ScheduledTaskSettingsSet -Compatibility Win8 -DeleteExpiredTaskAfter "00:00:00"
        $taskPrincipal = New-ScheduledTaskPrincipal -UserId 'domain\admin_account' -RunLevel Highest

        Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false 

        Register-ScheduledTask `
            -TaskName $taskName `
            -Action $taskAction `
            -Description "Upgrade Windows 10 to newest version" `
            -Settings $taskSettings `
            -Principal $taskPrincipal -Trigger $taskTrigger | Out-Null
    

        Set-ScheduledTask -TaskName $taskName `
            -User $taskPrincipal.UserID -Password $pass | Start-ScheduledTask        
    }
