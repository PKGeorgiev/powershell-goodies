$computers = Get-ADComputer -LDAPFilter "(&(objectCategory=Computer)(name=*))" | select -ExpandProperty Name

Invoke-Command -ComputerName $computers -ScriptBlock {
    [PSCustomObject]@{
        Hostname = (hostname)
        Pref = (Get-NetAdapterAdvancedProperty W*i -DisplayName *band*).DisplayValue
    }
} | ft