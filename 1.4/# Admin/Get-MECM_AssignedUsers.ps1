# Connect to MECM
    # Site Configuration
        $SiteCode = "PR1" # Site code
        $ProviderMachineName = "uscles832.agna.amgreetings.com" # SMS Provider machine name

    # Customizations
        $initParams = @{}

    # Import the ConfigurationManager.psd1 module
        if((Get-Module ConfigurationManager) -eq $null) {
            Import-Module "$($ENV:SMS_ADMIN_UI_PATH)\..\ConfigurationManager.psd1" @initParams
        }

    # Connect to the site's drive if it is not already present
        if((Get-PSDrive -Name $SiteCode -PSProvider CMSite -ErrorAction SilentlyContinue) -eq $null) {
            New-PSDrive -Name $SiteCode -PSProvider CMSite -Root $ProviderMachineName @initParams
        }

    # Set the current location to be the site code.
        Set-Location "$($SiteCode):\" @initParams

# Set Variables
    $Temp_Object = $null
    $Temp_HashTable = @{}
    $Temp_AllUsers = $null
    $Temp_Split1 = $null
    $Temp_Split2 = $null
    $Temp_Object = $null

# Get Data
    $Temp_AllUsers = Get-CMUser -Name * | Select-Object -Property Name,SMSID

# Create Objects
    foreach ($Item in $Temp_AllUsers) {
        # Remove Name characters that are not needed
            # Remove Prefix: "USAG\x000000 ("
                $Temp_Split1 = ($Item.Name -split "\(",2)[1]

            # Remove Last Character: ")"
                $Temp_Split2 = $Temp_Split1.Substring(0,$Temp_Split1.Length - 1)
                #Write-Host "$($Temp_Split2) = $($Item.SMSID)"

        # Construct Object
            $Temp_Object = [PSCustomObject]@{
                "SMSID" = $Item.SMSID
            }

        # Add Object to Parent HashTable with the Cleaned Up User Name as the Name
            $Temp_HashTable.$($Temp_Split2) = $Temp_Object
    }

# Output Data
    $Temp_HashTable | ConvertTo-Json -Depth 2 | Out-File ".\source\assigneduser.json"