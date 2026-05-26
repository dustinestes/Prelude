#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Form
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_Form
#    Description:  Module for drawing the form and other related functions.
#    Version:      1.0
#    Author:       Dustin Estes
#    Created:      2015-02-12
#    Owner:        Dustin Estes | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region


#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Show-Prelude_Form {
        <#
        .SYNOPSIS
        Processes input files, parameters, and variables and then constructs and shows the Windows Form to the user.

        .DESCRIPTION
        Processes input files, parameters, and variables and then constructs and shows the Windows Form to the user.

        .EXAMPLE
        Show-Prelude_Form
        Displays the Windows Form to the user.

        .INPUTS
        None

        .OUTPUTS
        Provides the button result as output. (i.e. OK, Cancel)

        .NOTES
        None

        .LINK
        https://learn.microsoft.com/en-us/dotnet/api/system.windows.forms?view=windowsdesktop-7.0

        #>

        [CmdletBinding()]
        Param(
            # [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            # HelpMessage="",
            # Position=0)]
            # [string]
            #     $Name
        )

        begin {
           # Write Output
               Write-Verbose "--------------------------------------------------------------------------------------------------"
               Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
               Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # ----------------------------------------------------------------------------------------------------
            #  Do not edit below this line
            # ----------------------------------------------------------------------------------------------------

            # Load Assemblies
                Add-Type -AssemblyName System.Windows.Forms
                Add-Type -AssemblyName System.Drawing

            # Create Form Object
                $Form = New-Object System.Windows.Forms.Form

                # Get Form Properties from JSON
                    $Form_Properties = $Config_Form.properties.psobject.Members | Where-Object -Property MemberType -eq "Noteproperty"

                # Iterate Through All Form Properties
                    foreach ($Property in $Form_Properties) {
                        if ($Property.Name -eq "size") {
                            $Form.$($Property.Name) = $Property.Value
                        }
                        else {
                            $Form.$($Property.Name) = $Property.Value
                        }
                    }

            # # Create Menu Controls
            #     $Menu = New-Object System.Windows.Forms.MenuStrip
            #     $Form.Controls.Add($Menu)

            # Create Field Controls
                foreach ($Field in $Config_Fields.psobject.properties) {
                    # Set Variables
                        $Calculated_Height = $null

                    # Create Variables for Referencing Values Later
                        foreach ($Item in $Field.Value.psobject.Properties) {
                            New-Variable -Name $("Prelude_Field_" + $Field.Name  + "_" + $Item.Name) -Value $Item.Value -Scope Global -Force
                        }

                    # Create Control Object
                        $Temp_Field = New-Object $Field.Value.type -InformationAction SilentlyContinue

                    # Iterate Through All Field Properties
                        foreach ($Property in $Field.Value.properties.psobject.Properties) {
                            if ($Property.Name -eq "size") {
                                if ($Field.Value.type -eq "System.Windows.Forms.Button") {
                                    $Temp_Field.$($Property.Name) = $Property.Value
                                }
                                else {
                                    # Determine Dynamic Height of Control
                                        if ([math]::ceiling($Field.Value.properties.text.Length / 74) -gt 1) {
                                            $Calculated_Height = [int32]($Config_columns.$($Property.value).properties.size -split ",")[1] * [math]::ceiling($Field.Value.properties.text.Length / 74)
                                        }
                                        else {
                                            $Calculated_Height = [int32]($Config_columns.$($Property.value).properties.size -split ",")[1]
                                        }

                                    # Apply Size Values
                                        $Temp_Field.$($Property.Name) = New-Object System.Drawing.Size(
                                            [int32]($Config_columns.$($Property.value).properties.size -split ",")[0],
                                            $Calculated_Height
                                        )
                                }
                            }
                            elseif ($Property.Name -eq "items") {
                                # Add Items
                                    switch ($Field.Value.properties.items.GetType().BaseType.FullName) {
                                        'System.Array' {
                                            foreach ($Item in $Field.Value.properties.items) {
                                                [void] $Temp_Field.Items.Add($Item)
                                            }
                                        }

                                        'System.Object' {
                                            foreach ($Item in $Field.Value.properties.items.psobject.Properties) {
                                                if ($Item.Name -ne "Length") {
                                                    [void] $Temp_Field.Items.Add($Item.Name)
                                                }
                                                else {
                                                    # Do Nothing
                                                }
                                            }
                                        }
                                        Default { <# Do Nothing #>}
                                    }
                            }
                            else {
                                $Temp_Field.$($Property.Name) = $Property.Value
                            }
                        }

                    # Add Source Content Based On JSON Config File (Overrides Above)
                        switch ($Field.Value.source.type) {
                            'File' {
                                # Clear Previous Field Entries
                                    $Temp_Field.Items.Clear()

                                # Get File Content
                                    try {
                                        $Temp_Field_source_content = Get-Content -Path $Field.Value.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                                    }
                                    catch {
                                        Write-Host "        Error: Failed to Import Field Source File"
                                        Write-Host "        Path: $($Field.Value.source.path)"
                                        Write-Host "            $($PSItem.Exception.Message)"
                                        Exit 1203
                                    }

                                # Add Source to Global Variables for Referencing Values Later
                                    New-Variable -Name $("Prelude_Field_" + $Field.Name + "_source_content") -Value $Temp_Field_source_content -Scope Global -Force

                                # Add Items
                                    switch ($Temp_Field_source_content.GetType().BaseType.FullName) {
                                        'System.Array' {
                                            foreach ($Item in $Temp_Field_source_content) {
                                                [void] $Temp_Field.Items.Add($Item)
                                            }
                                        }

                                        'System.Object' {
                                            foreach ($Item in $Temp_Field_source_content.psobject.Properties) {
                                                [void] $Temp_Field.Items.Add($Item.Name)

                                                # if ($Temp_Field.Name -eq "ActiveDirectory_OU") {
                                                #     foreach ($ChildItem in $Item.Value.activedirectoryou.psobject.Properties) {
                                                #         # [void] $Temp_Field.Items.Add($ChildItem.Value)

                                                #         Write-Host "Help"
                                                #     }
                                                # }
                                                # else {
                                                #     [void] $Temp_Field.Items.Add($Item.Name)
                                                # }

                                            }
                                        }
                                        Default { <# Do Nothing #>}
                                    }
                            }
                            'Property' {
                                # Clear Previous Field Entries
                                    $Temp_Field.Items.Clear()

                                # Get File Content
                                    try {
                                        $Temp_Field_source_content = Get-Content -Path $Field.Value.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                                    }
                                    catch {
                                        Write-Host "        Error: Failed to Import Field Source File"
                                        Write-Host "        Path: $($Field.Value.source.path)"
                                        Write-Host "            $($PSItem.Exception.Message)"
                                        Exit 1203
                                    }

                                # Add Source to Global Variables for Referencing Values Later
                                    New-Variable -Name $("Prelude_Field_" + $Field.Name + "_source_content") -Value $Temp_Field_source_content -Scope Global -Force

                                # Add Items
                                    switch ($Temp_Field_source_content.GetType().BaseType.FullName) {
                                        'System.Array' {
                                            foreach ($Item in $Temp_Field_source_content) {
                                                [void] $Temp_Field.Items.Add($Item)
                                            }
                                        }

                                        'System.Object' {
                                            foreach ($Item in $Temp_Field_source_content.psobject.Properties.Value.$($Field.Value.source.propertyname)) {
                                                # Find the Value that Matches the Device Type
                                                    #[void] $Temp_Field.Items.Add($Item.Value)

                                                    foreach ($ChildItem in $Item.psobject.Properties) {
                                                        if ($ChildItem.Value -ne "") {
                                                            [void] $Temp_Field.Items.Add($ChildItem.Value)
                                                        }
#                                                        [void] $Temp_Field.Items.Add($ChildItem.Value)
                                                    }
                                            }
                                        }
                                        Default { <# Do Nothing #>}
                                    }
                            }
                            'None' { <# Do Nothing. This is the desired result of None. #>}
                            Default { <# Do Nothing. If no valid value is provided then nothing should be done. #> }
                        }

                    # Add Events if Enabled
                        foreach ($Item in $Field.Value.events.psobject.Properties) {
                            if ($Item.Value.enabled -eq $true) {
                                # Validate Function Exists in events.psm1 File
                                    try {
                                        if ((Get-Command -Name $Item.Value.function -ErrorAction SilentlyContinue).module.path -like "*modules\events.psm1") {
                                            $Temp_Field.$($Item.Name)({
                                                # Add Function
                                                    & (Get-Variable -Name "Prelude_Field_$($This.Name)_events").value.psobject.properties.value.function
                                            })
                                        }
                                        else {
                                            Write-Host "        Error: Failed to find the defined function within the events.psm1 module file"
                                            Write-Host "        Function: $($Item.Value.function)"
                                            Write-Host "            $($PSItem.Exception.Message)"
                                            Exit 1400
                                        }
                                    }
                                    catch {
                                        Write-Host "        Error: Unknown error occurred during Field event creation"
                                        Write-Host "        Function: $($Item.Value.function)"
                                        Write-Host "            $($PSItem.Exception.Message)"
                                        Exit 1400
                                    }
                            }
                        }

                    # Add Control to the Form
                        $Form.Controls.Add($Temp_Field)

                    # Set Form Accept Button
                        if ($Field.Value.form.acceptbutton -eq $true) {
                            $Form.AcceptButton = $Temp_Field
                        }

                    # Add Control to Global Variables for Referencing Values Later
                        $Form_Field_VariableName = "Prelude_Field_" + $Field.Name + "_control"
                        New-Variable -Name $Form_Field_VariableName -Value $Temp_Field -Scope Global -Force
                }

            # Add Event to Form
                $Form.Add_Shown({
                    # Run Function
                        & Invoke-Prelude_Event_FormShown
                })

            # Display Form
                $Return = $Form.ShowDialog()

            # Process Input and Store in Variables
                if ($Return -eq [System.Windows.Forms.DialogResult]::OK) {
                    New-Variable -Name Return_ButtonChoice -Value "OK" -Scope "Global" -Force
                }
                elseif ($Return -eq [System.Windows.Forms.DialogResult]::Cancel) {
                    New-Variable -Name Return_ButtonChoice -Value "Cancel" -Scope "Global" -Force
                    Exit 1001
                }
                else {
                    # Do Nothing
                }

            # Release All Resources Held by Any Managed Objects
                $Form.Dispose()
        }

        end {
            # Write Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

#EndRegion Main Functions

