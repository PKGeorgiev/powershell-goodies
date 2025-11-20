$users = Get-ADUser -LDAPFilter "(&(ObjectCategory=Person)(userprincipalname=*))" 
$users | Set-ADUser -PasswordNeverExpires $true