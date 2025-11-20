$records = Get-DnsServerResourceRecord -ZoneName mydomain.local | ? { $_.RecordType -eq "A" } | sort HostName

ForEach ($Entry in $records) {    
	$RecordName = ($Entry.HostName).ToUpper()
	$RecordDN = (Get-ADObject –Identity $Entry.DistinguishedName)
	$Owner = (Get-Acl -Path "ActiveDirectory:://RootDSE/$RecordDN").Owner
    $recName = "NETBIOS_DOMAIN_NAME\{0}" -f $RecordName
	$OwnerCheck = $Owner.Contains($recName)
	
If ($OwnerCheck -eq $true){
		#Write-Host "Record name owner is the machine.  $Recordname record owner is:  $Owner"
	}
	Else{
        # Match only records that correspond to the naming convention
        if ($Recordname -imatch "^[a-z]{2}\d\d\d$") {
		    Write-Host ("{0,20}: $Owner" -f $Recordname)
            #$Entry | Remove-DnsServerResourceRecord -ZoneName mydomain.local -Force
            #break
        }
    }
}