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
    $Object_Steps = @()

    $TaskSequence_Name      = "DEV - Windows 10 - v1.4.06"
    $TaskSequence_Object    = $null
    $TaskSequence_Steps     = $null

    # Suppress Warning Message
    $CMPSSuppressFastNotUsedCheck = $true

# Get Data
    $TaskSequence_Object = Get-CMTaskSequence -Name $TaskSequence_Name
    $TaskSequence_Steps = $TaskSequence_Object | Get-CMTaskSequenceStep

    #$TaskSequence_StepConditions = $TaskSequence_Steps | Get-CMTaskSequenceStepCondition


# Iterate Through Steps
    foreach ($Item in $TaskSequence_Steps) {

        # Construct Object
            $Temp_Object = [PSCustomObject]@{
                "Name"      = $Item.Name
                "Description"       = $Item.Description
                "Enabled"           = $Item.Enabled
                "ContinueOnError"   = $Item.ContinueOnError
                "Object Class"      = $Item.ObjectClass
            }

        # Add Object to Parent HashTable with the Cleaned Up User Name as the Name
            $Object_Steps += $Temp_Object
    }

# Output to File
    $Object_Steps | ConvertTo-Csv -Delimiter "," | Out-File -FilePath "$($PSScriptRoot)\Output_TaskSequence_Steps.csv"
