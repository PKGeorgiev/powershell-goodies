
#$creds = Get-Credential
$computers = @("pc1", "pc2", "pc3")

Invoke-Command -ComputerName $computers -Credential $creds -ErrorAction SilentlyContinue -ScriptBlock {
    
    Get-ChildItem -Recurse 'c:\Users\*\source\**\*.exe' | Remove-Item -Verbose
}