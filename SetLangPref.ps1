Get-ADUser -Filter * -SearchBase "OU=Users,OU=your_ou,DC=mydomain,DC=local" | Set-ADObject -Replace @{"PreferredLanguage" = "en-us"}

