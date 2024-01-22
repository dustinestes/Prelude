#-------------------------------------------------------------------------------------------------------------#
#    American Greetings - Modules - Form
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  ag_Form
#    Description:  Module for drawing the form and other related functions.
#    Version:      1.0
#    Author:       Dustin Estes | Insight
#    Created:      2023-06-29
#    Owner:        Insight Direct USA | All rights reserved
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

    function Show-ag_Form {
        <#
        .SYNOPSIS
        Processes input files, parameters, and variables and then constructs and shows the Windows Form to the user.

        .DESCRIPTION
        Processes input files, parameters, and variables and then constructs and shows the Windows Form to the user.

        .EXAMPLE
        Show-ag_Form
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
                foreach ($Field in $Config_Fields) {
                    # Set Variables
                        $Calculated_Height = $null

                    # Create Control Object
                        $Temp_Field = New-Object $Field.type -InformationAction SilentlyContinue

                    # Get Field Properties from JSON
                        $Field_Properties = $Field.properties.psobject.Members | Where-Object -Property MemberType -eq "Noteproperty"
                        #$Field_Properties = $Field.psobject.Properties.value

                    # Iterate Through All Field Properties
                        foreach ($Property in $Field_Properties) {
                            if ($Property.Name -eq "size") {
                                # Determine Dynamic Height of Control
                                    if ([math]::ceiling($Field.properties.text.Length / 74) -gt 1) {
                                        $Calculated_Height = [int32]($Config_columns.$($Property.value).properties.size -split ",")[1] * [math]::ceiling($Field.properties.text.Length / 74)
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
                            elseif ($Property.Name -eq "items") {
                                # Add Items
                                    $Source_ContentType = $Field.properties.items.GetType().BaseType.FullName

                                    if ($Source_ContentType -eq "System.Array") {
                                        foreach ($Item in $Field.properties.items) {
                                            [void] $Temp_Field.Items.Add($Item)
                                        }
                                    }
                                    elseif ($Source_ContentType -eq "System.Object") {
                                        $Object_Properties = $Field.properties.items.psobject.Members | Where-Object -Property MemberType -eq "Noteproperty"

                                        foreach ($Item in $Object_Properties) {
                                            [void] $Temp_Field.Items.Add($Item.Value)
                                        }
                                    }
                            }
                            else {
                                $Temp_Field.$($Property.Name) = $Property.Value
                            }
                        }

                    # Add Source Content Based On JSON Config File (Overrides Above)
                        switch ($Field.source.type) {
                            'File' {
                                # Clear Previous Field Entries
                                    $Temp_Field.Items.Clear()
                                
                                # Get File Content
                                    try {
                                        $Temp_Field_Values = Get-Content -Path $Field.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                                    }
                                    catch {
                                        Write-Host "        Error: Failed to Import Field Source File"
                                        Write-Host "        Path: $($Field.source.path)"
                                        Write-Host "            $($PSItem.Exception.Message)"
                                        Exit 1203
                                    }

                                # Add Source to Global Variables for Referencing Values Later
                                    $Form_Field_SourceName = "AG_Field_Source_" + $Field.properties.Name
                                    New-Variable -Name $Form_Field_SourceName -Value $Temp_Field_Values -Scope Global -Force

                                # Add Items
                                    $Source_ContentType = $Temp_Field_Values.GetType().BaseType.FullName

                                    if ($Source_ContentType -eq "System.Array") {
                                        foreach ($Item in $Temp_Field_Values.GetEnumerator()) {
                                            [void] $Temp_Field.Items.Add($Item)
                                        }
                                    }
                                    elseif ($Source_ContentType -eq "System.Object") {
                                        $Object_Properties = $Temp_Field_Values | Get-Member -MemberType "Noteproperty"

                                        foreach ($Item in $Object_Properties) {
                                            [void] $Temp_Field.Items.Add($Item.Name)
                                        }
                                    }
                            }
                            'Field' {
                                # Clear Previous Field Entries
                                    $Temp_Field.Items.Clear()
                                
                                # Get File Content
                                    try {
                                        $Temp_Field_Values = Get-Content -Path $Field.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                                    }
                                    catch {
                                        Write-Host "        Error: Failed to Import Field Source File"
                                        Write-Host "        Path: $($Field.source.path)"
                                        Write-Host "            $($PSItem.Exception.Message)"
                                        Exit 1203
                                    }

                                # Add Source to Global Variables for Referencing Values Later
                                    $Form_Field_SourceName = "AG_Field_Source_" + $Field.properties.Name
                                    New-Variable -Name $Form_Field_SourceName -Value $Temp_Field_Values -Scope Global -Force

                                # Add Items
                                    $Source_ContentType = $Temp_Field_Values.GetType().BaseType.FullName

                                    if ($Source_ContentType -eq "System.Array") {
                                        foreach ($Item in $Temp_Field_Values.GetEnumerator()) {
                                            [void] $Temp_Field.Items.Add($Item)
                                        }
                                    }
                                    elseif ($Source_ContentType -eq "System.Object") {
                                        foreach ($Item in $Temp_Field_Values.psobject.Properties) {
                                            [void] $Temp_Field.Items.Add($Item.Value.$($Field.source.fieldname))
                                        }
                                    }
                            }
                            'None' { <# Do Nothing. This is the desired result of None. #>}
                            Default { <# Do Nothing. If no valid value is provided then nothing should be done. #> }
                        }

                    # Add Events to the Fields
                        switch ($Temp_Field.Name) {
                            'Site_Input' {
                                if ((Get-Variable -Name "AG_Field_Source_$($Temp_Field.Name)") -notin "",$null) {
                                    $Temp_Field.Add_SelectedIndexChanged({
                                        # Update Form Fields
                                            $AG_Field_Control_ActiveDirectoryOU_Input.SelectedItem = $($AG_Field_Source_Site_Input.$($AG_Field_Control_Site_Input.SelectedItem).activedirectoryou)
                                            $AG_Field_Control_TimeZone_Input.SelectedItem = $($AG_Field_Source_Site_Input.$($AG_Field_Control_Site_Input.SelectedItem).timezone)
                                    })
                                }
                            }
                            Default {}
                        }










































                    # Add Control to the Form
                        $Form.Controls.Add($Temp_Field)

                    # Add Control to Global Variables for Referencing Values Later
                        $Form_Field_VariableName = "AG_Field_Control_" + $Field.properties.name
                        New-Variable -Name $Form_Field_VariableName -Value $Temp_Field -Scope Global -Force
                }

            # Create Button Controls
                foreach ($Button in $Config_Buttons) {
                    # Set Variables
                        $Temp_Button = $null
                    
                    # Create Control Object
                        $Temp_Button = New-Object $Button.type

                    # Get Button Properties from JSON
                        $Button_Properties = $Button.properties.psobject.Members | Where-Object -Property MemberType -eq "Noteproperty"

                    # Iterate Through All Button Properties
                        foreach ($Property in $Button_Properties) {
                            if ($Property.Name -eq "size") {
                                $Temp_Button.$($Property.Name) = $Property.Value
                            }
                            else {
                                $Temp_Button.$($Property.Name) = $Property.Value
                            }
                        }

                    # Add Control to the Form
                        $Form.Controls.Add($Temp_Button)

                    # Set Form Accept Button
                        if ($Button.form.acceptbutton -eq $true) {
                            $Form.AcceptButton = $Temp_Button
                        }
                }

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

