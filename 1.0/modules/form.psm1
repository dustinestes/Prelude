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


#End Region Helper Functions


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

            # Set Form Properties
                $Form = New-Object System.Windows.Forms.Form
                $Form.Icon = New-Object System.Drawing.Icon($Config_Form.properties.titlebar.icon)
                $Form.Text = $Config_Form.properties.titlebar.title

                $Form.Size = New-Object System.Drawing.Size($Config_Form.properties.sizing.width,$Config_Form.properties.sizing.height)

                $Form.ControlBox = $Config_Form.properties.controlbox.enabled
                $Form.HelpButton = $Config_Form.properties.controlbox.helpbutton_visible
                $Form.MaximizeBox = $Config_Form.properties.controlbox.maximizeBox_visible
                $Form.MinimizeBox = $Config_Form.properties.controlbox.minimizebox_visible

                $Form.BackColor = $Config_Form.properties.other.backgroundcolor
                $Form.FormBorderStyle = $Config_Form.properties.other.borderstyle
                $Form.StartPosition = $Config_Form.properties.other.startposition
                $Form.Topmost = $Config_Form.properties.other.keepontop

            # # Create Menu Strip
            #     $Menu = New-Object System.Windows.Forms.MenuStrip
            #     $Form.Controls.Add($Menu)


            # Create Fields
                foreach ($Field in $Config_Fields) {
                    # Set Variables
                        $Calculated_Height = $null

                    # Create Control Object
                        $Temp_Field = New-Object $Field.content.type -InformationAction SilentlyContinue

                    # Perform Type-Specific Configurations
                        switch ($Field.content.type) {
                            # Operations for All Form Content Types
                                {$_ -like "*"} {
                                    # Identification Properties
                                        $Temp_Field.Name = $Field.name
                                        $Temp_Field.TabIndex = $Field.tabindex

                                    # Set Size & Location
                                        # Determine Dynamic Height of Control
                                            if ([math]::ceiling($Field.content.text.Length / 74) -gt 1) {
                                                $Calculated_Height = $Config_Columns.$($Field.properties.size).properties.size.height * [math]::ceiling($Field.content.text.Length / 74)
                                            }
                                            else {
                                                $Calculated_Height = $Config_Columns.$($Field.properties.size).properties.size.height
                                            }

                                        $Temp_Field.Size = New-Object System.Drawing.Size(
                                            $Config_Columns.$($Field.properties.size).properties.size.width,
                                            $Calculated_Height
                                        )

                                        $Temp_Field.Location = New-Object System.Drawing.Point(
                                            $Field.properties.location.horizontal,
                                            $Field.properties.location.vertical
                                        )

                                    # Stylize the Control
                                        $Temp_Field.BackColor = $Field.properties.color
                                        #$Temp_Field.BorderStyle = $Field.properties.borderstyle

                                    # Add Content Text
                                        $Temp_Field.Text = $Field.content.text

                                    # Configure Default Enabled State
                                        $Temp_Field.Enabled = [System.Convert]::ToBoolean($Field.content.enabled)
                                }

                            # Operations Only Supported by Label Content Types
                                {$_ -eq "System.Windows.Forms.Label"} { 
                                    
                                }

                            # Operations Only Supported by ComboBox Content Types
                                {$_ -eq "System.Windows.Forms.ComboBox"} {
                                    # Configure List Sorting
                                        $Temp_Field.Sorted = [System.Convert]::ToBoolean($Field.content.sorted)

                                    # Add Items
                                        $Source_ContentType = $Field.content.items.GetType().BaseType.FullName

                                        if ($Source_ContentType -eq "System.Array") {
                                            foreach ($Item in $Field.content.items) {
                                                $Temp_Field.Items.Add($Item)
                                            }
                                        }
                                        elseif ($Source_ContentType -eq "System.Object") {
                                            $Object_Properties = $Field.content.items.psobject.Members | Where-Object -Property MemberType -eq "Noteproperty"

                                            foreach ($Item in $Object_Properties) {
                                                $Temp_Field.Items.Add($Item.Value)
                                            }
                                        }
                                }

                            # Operations Only Supported by Checkbox Content Types
                                {$_ -eq "System.Windows.Forms.Checkbox"} {
                                    $Temp_Field.Checked = [System.Convert]::ToBoolean($Field.content.checked)
                                }

                            Default { <# No Default Action #> }
                        }

                    # Add Control to the Form
                        $Form.Controls.Add($Temp_Field)

                    # Add Control to Global Variables for Referencing Values Later
                        $Form_Field_VariableName = "Field_" + $Field.name
                        New-Variable -Name $Form_Field_VariableName -Value $Temp_Field -Scope Global -Force
                }

            # Create Buttons
                foreach ($Button in $Config_Buttons) {
                    # Set Variables
                        $Temp_Button = $null
                    
                    # Create Control Object
                        $Temp_Button = New-Object $Button.content.type
                    
                    # Configure Control
                        $Temp_Button.Location = New-Object System.Drawing.Point(
                            $Button.properties.location.horizontal,
                            $Button.properties.location.vertical
                        )
                        $Temp_Button.Size = New-Object System.Drawing.Size(
                            $Button.properties.size.width,
                            $Button.properties.size.height
                        )
                        $Temp_Button.Text = $Button.content.text
                        $Temp_Button.DialogResult = $($Button.properties.dialogresult)

                        $Form.Controls.Add($Temp_Button)

                    # Set Form Accept Button
                        if ([System.Convert]::ToBoolean($Button.content.acceptbutton) -eq $true) {
                            $Form.AcceptButton = $Temp_Button
                        }
                }


            # Display Form
                $Return = $Form.ShowDialog()

            # Process Input
                if ($Return -eq [System.Windows.Forms.DialogResult]::OK) {
                    New-Variable -Name Return_ButtonChoice -Value "OK" -Scope "Global" -Force
                }
                elseif ($Return -eq [System.Windows.Forms.DialogResult]::Cancel) {
                    New-Variable -Name Return_ButtonChoice -Value "Cancel" -Scope "Global" -Force
                    Exit 1001
                }
                else {
                    #Pause
                }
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

#End Region Main Functions

