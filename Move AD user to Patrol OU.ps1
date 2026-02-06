$users = Import-Csv "C:\Temp\trainee.csv"

$targetOU = "#### PASTE DISTINGUISH NAME HERE ####"

foreach ($u in $users) {

    $matches = Get-ADUser `
        -Filter "Surname -eq '$($u.LastName)' -and GivenName -eq '$($u.FirstName)'" `
        -Properties GivenName, Surname, Mobile, DistinguishedName, SamAccountName

    if (-not $matches) {
        Write-Host "NOT FOUND: $($u.FirstName) $($u.LastName)" -ForegroundColor Yellow
        continue
    }

    $selected = $matches |
        Select-Object GivenName, Surname, SamAccountName, Mobile, DistinguishedName |
        Out-GridView -Title "Select user(s) to move for $($u.FirstName) $($u.LastName)" -PassThru

    foreach ($user in $selected) {
        Move-ADObject -Identity $user.DistinguishedName -TargetPath $targetOU
        Write-Host "Moved: $($user.GivenName) $($user.Surname) ($($user.SamAccountName))"
    }
}
