

$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)((name=*)))" `
    | select -ExpandProperty DNSHostName | Sort-Object {Get-Random}

$results = Invoke-Command -ComputerName $computers -ErrorAction SilentlyContinue -ScriptBlock {
    hostname

    $users = Get-ChildItem -Path C:\Users | select -ExpandProperty Name

    foreach($user in $users) {
        if (Test-Path -Path "C:\Users\$user\source" -ErrorAction SilentlyContinue) {
            $res = Get-ChildItem -Path "C:\Users\$user\source" -File -Recurse -Filter "*.exe" | select @{n='Name';e={$_.Name}}, @{n='Path';e={$_.Directory}}, @{n='User';e={$user}}, @{n='Computer';e={$env:COMPUTERNAME}}, @{n='Created';e={$_.CreationTime.ToString("s").Replace("T", " ")}}, @{n='Accessed';e={$_.LastAccessTime.ToString("s").Replace("T", " ")}} # | select -ExpandProperty Name
            Write-Output $res
        }
    }        
} 

$dt = (Get-Date).ToString("s").Replace(":", "_")
$results | Select Computer, User, Name, Path, Created, Accessed | ConvertTo-Csv | Out-File -FilePath C:\Temp\ExeList-$dt.txt -Encoding utf8 -Force