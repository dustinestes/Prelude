<# ------------------------------------------------------------------------------------------------------------------------------------------
    American Greetings - Imaging LTI
---------------------------------------------------------------------------------------------------------------------------------------------

    Author:     Dustin Estes | Insight
    Copyright:  Insight Direct USA | All rights reserved
                THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS “AS IS” AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING,
                BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT
                SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
                DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR 
                BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT 
                (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
                SUCH DAMAGE.
    Created:    2023-06-28
    Version:    1.0

    Description:
        Presents a Light Touch Interface (LTI) to the user during the Imaging Task Sequence. The LTI is used to gather information from the 
        user that determines the desired image and configuration that should be applied to the device.

    Note:
        This has not been tested from a remote device or console; only from the Local Server.

    Prerequisites:
        None

    How to Use:
        1. Add all content associated with the LTI to a Package within MECM
        2. Add a step in the Task Sequence referencing this content package and using the following command line:

        3. Run the Task Sequence

    Operation:
        The script functions as follows:
            - 

    Exit Codes:
        Provide a table of the exit codes that are in the script so the reader can quickly identify the code to its
        reason for termination.
            0       The script processed successfully
         1000       The MECM Task Sequence Environment could not be initialized
         1001       User quit the script
         1011       Incorrect Operating System

    Snippets
        # Step Name
            Write-Host "  - <step name>: " -NoNewline
            if (<analysis logic>) {
                Write-Host " Failure" -ForegroundColor Red
                Return
            }
            else {
                Write-Host " Success" -ForegroundColor Green
            }
    
        # Step Name
            Write-Host "  - <step name>: " -NoNewline
            try {
                <cmdlet action> -ErrorAction Stop | Out-Null
                Write-Host " Success" -ForegroundColor Green
            }
            catch {
                Write-Host " Failure  >  $($Error[0].Exception.Message)" -ForegroundColor Red
                $PSCmdlet.ThrowTerminatingError($PSItem)
            }

------------------------------------------------------------------------------------------------------------------------------------------ #>
Clear-Host


<# ------------------------------------------------------------------------------------------------------------------------------------------
    [RegionName]
---------------------------------------------------------------------------------------------------------------------------------------------
    [RegionDescription]
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region


#EndRegion [RegionName]
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize Script
---------------------------------------------------------------------------------------------------------------------------------------------
    Section for initializing the script
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    # Import Initial Files
        $Config_Initialize          = Get-Content -Raw ".\configs\initialize.json" | ConvertFrom-Json
        Import-Module -Name ".\modules\environment.psm1"

    # Script Information
        $Script_Timestamp_Start     = Get-ag_TimeStamp

    # # User Information
        $User_SecurityObject        = Invoke-Expression $Config_Initialize.environment.user -ErrorAction Stop

    # Paths
        $Path_OutputFolder          = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.environment.path)
        
    # Logging
        $Log_Folder                 = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.logging.path)
        $Log_Name                   = $Config_Initialize.logging.filename
        $Log_Path                   = $Log_Folder + "\" + $Log_Name

#EndRegion Initialize
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize Logging
---------------------------------------------------------------------------------------------------------------------------------------------
    Section for initializing the logging
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    # Start Section Logging
        Write-Host "  Initialize Logging"

    # Set Log Path
        Write-Host "    - Set Variables"
        Write-Host "        Folder:"$Log_Folder
        Write-Host "        Name:"$Log_Name
        Write-Host "        Path:"$Log_Path

    # Begin Transcript Logging
        Write-Host "    - Start Transcript: " -NoNewline
        try {
            Start-Transcript -Path $Log_Path -Append -Force -ErrorAction Stop | Out-Null
            Write-Host "Success" -ForegroundColor Green
        }
        catch {
            Write-Host "Failure" -ForegroundColor Red
            Write-Host "        $($PSItem.Exception.Message)"
            Exit 1001
        }

    # End Section Logging
        Write-Host "  End: Initialize Logging"
        Write-Host ""

    # Write Log Header
        Write-Host "------------------------------------------------------------------------------"
        Write-Host "  American Greetings - Imaging LTI"
        Write-Host "------------------------------------------------------------------------------"
        Write-Host "    Author:    Dustin Estes | Insight"
        Write-Host "    Company:   Insight Direct USA"
        Write-Host "    Date:      2023-06-28"
        Write-Host "    Copyright: Insight Direct USA | All rights reserved"
        Write-Host "    Purpose:   Presents a Light Touch Interface (LTI) to the user during the"
        Write-Host "               Imaging Task Sequence."
        Write-Host "------------------------------------------------------------------------------"
        Write-Host ""
        Write-Host "  Script Execution Start:" $Script_Timestamp_Start
        Write-Host ""
        Write-Host "------------------------------------------------------------------------------"
        Write-Host ""

#EndRegion Initialize Logging
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Import Content
---------------------------------------------------------------------------------------------------------------------------------------------
    Import all content necessary for use within the script
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    # Import PowerShell Modules
        Import-Module -Name ".\modules\form.psm1"

    # Import JSON Config Files
        $Config_Buttons         = Get-Content -Raw ".\configs\buttons.json" | ConvertFrom-Json
        $Config_Columns         = Get-Content -Raw ".\configs\columns.json" | ConvertFrom-Json
        $Config_Fields          = Get-Content -Raw ".\configs\fields.json" | ConvertFrom-Json
        $Config_Form            = Get-Content -Raw ".\configs\form.json" | ConvertFrom-Json

#EndRegion Import Content
<# --------------------------------------------------------------------------------------------------------------------------------------- #>



New-ag_Form

Pause












# MECM Task Sequence Environment
    try {
        # Create ComObject
            $Object_TSProgressUI = New-Object -ComObject Microsoft.SMS.TSProgressUI -ErrorAction SilentlyContinue
        
        # Close Progress UI
            $Object_TSProgressUI.CloseProgressDialog()
    }
    catch {
        Write-Host "    - Error: Could not create COM Object"
        Write-Host "          $($PSItem.Exception.Message)"
        #Exit 1000
    }

<# ---------------------------------------------------------------------------------------------
    Initialize MECM Task Sequence Environment
------------------------------------------------------------------------------------------------
    Create COM Objects and get data from the MECM Environment
------------------------------------------------------------------------------------------------ #>
#Region

    # Start Section Logging
    Write-Host "Start: Initialize MECM Task Sequence Environment"

    # Create TSEnvironment ComObject
        Write-Host "  - Create TS ComObject: " -NoNewline
        try {
            $Object_TSEnvironment = New-Object -ComObject Microsoft.SMS.TSEnvironment -ErrorAction Stop
            Write-Host " Success" -ForegroundColor Green
        }
        catch {
            Write-Host " Failure  >  $($Error[0].Exception)" -ForegroundColor Red
            $PSCmdlet.ThrowTerminatingError($PSItem)
            Exit 1101
        }

    # Close TS Progress UI
        Write-Host "  - Close Progress UI: " -NoNewline
        try {
            $Object_TSProgressUI = New-Object -ComObject Microsoft.SMS.TSProgressUI -ErrorAction Stop
            $Object_TSProgressUI.CloseProgressDialog() # -ErrorAction Stop
            Write-Host " Success" -ForegroundColor Green
        }
        catch {
            Write-Host " Failure  >  $($Error[0].Exception)" -ForegroundColor Red
            $PSCmdlet.ThrowTerminatingError($PSItem)
            Exit 1102
        }

    # End Section Logging
        Write-Host "End: Initialize MECM Task Sequence Environment"

#EndRegion Initialize MECM Task Sequence Environment









    




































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
                $Calculated_Height = $null

                $Temp_Field = New-Object $Field.content.type
                $Temp_Field.Location = New-Object System.Drawing.Point(
                    $Field.properties.location.horizontal,
                    $Field.properties.location.vertical
                )

                # Increase size to accomodate long text
                    if ([math]::ceiling($Field.content.text.Length / 74) -gt 1) {
                        $Calculated_Height = $Config_Columns.$($Config_Fields.properties.size).properties.size.height * [math]::ceiling($Field.content.text.Length / 74)
                    }
                    else {
                        $Calculated_Height = $Config_Columns.$($Config_Fields.properties.size).properties.size.height
                    }

                $Temp_Field.Size = New-Object System.Drawing.Size(
                    $Config_Columns.$($Config_Fields.properties.size).properties.size.width,
                    $Calculated_Height
                )
                $Temp_Field.Text = $Field.content.text
                $Temp_Field.BackColor = "165, 165, 165"
                $Form.Controls.Add($Temp_Field)
    }








# Layout: 100%
    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(10,70)
        $Label.Size = New-Object System.Drawing.Size(365,20)
        $Label.Text = "100% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(10,90)
        $TextBox.Size = New-Object System.Drawing.Size(365,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})


# Layout: 50% | 50%
    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(10,120)
        $Label.Size = New-Object System.Drawing.Size(172.5,20)
        $Label.Text = "50% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(10,140)
        $TextBox.Size = New-Object System.Drawing.Size(172.5,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})

    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(202.5,120)
        $Label.Size = New-Object System.Drawing.Size(172.5,20)
        $Label.Text = "50% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(202.5,140)
        $TextBox.Size = New-Object System.Drawing.Size(172.5,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})


# Layout: 25% | 75%
    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(10,170)
        $Label.Size = New-Object System.Drawing.Size(76.25,20)
        $Label.Text = "25% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(10,190)
        $TextBox.Size = New-Object System.Drawing.Size(76.25,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})

    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(106.25,170)
        $Label.Size = New-Object System.Drawing.Size(268.75,20)
        $Label.Text = "75% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(106.25,190)
        $TextBox.Size = New-Object System.Drawing.Size(268.75,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})  

# Layout: 75% | 25%
    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(10,220)
        $Label.Size = New-Object System.Drawing.Size(268.75,20)
        $Label.Text = "75% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(10,240)
        $TextBox.Size = New-Object System.Drawing.Size(268.75,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})  

    # Create Label Control
        $Label = New-Object System.Windows.Forms.Label
        $Label.Location = New-Object System.Drawing.Point(298.75,220)
        $Label.Size = New-Object System.Drawing.Size(76.25,20)
        $Label.Text = "25% Width"
        $Form.Controls.Add($Label)

    # Create Input Control
        $TextBox = New-Object System.Windows.Forms.TextBox
        $TextBox.Location = New-Object System.Drawing.Point(298.75,240)
        $TextBox.Size = New-Object System.Drawing.Size(76.25,20)
        $Form.Controls.Add($TextBox)
        $Form.Add_Shown({$TextBox.Select()})

# Create Buttons
    foreach ($Button in $Config_Buttons) {
        $Temp_Button = $null
        $Temp_Button = New-Object System.Windows.Forms.Button
        $Temp_Button.Location = New-Object System.Drawing.Point(
            $Button.properties.location.horizontal,
            $Button.properties.location.vertical
        )
        $Temp_Button.Size = New-Object System.Drawing.Size(
            $Button.properties.size.width,
            $Button.properties.size.height
        )
        $Temp_Button.Text = $Button.properties.label
        $Temp_Button.DialogResult = $($Button.properties.result)
        $Form.AcceptButton = $Temp_Button
        $Form.Controls.Add($Temp_Button)
    }


# Display Form
    $Result = $Form.ShowDialog()

# Process Input
    if ($Result -eq [System.Windows.Forms.DialogResult]::OK) {
        $x = $TextBox.Text
        #Pause
    }
    elseif ($Result -eq [System.Windows.Forms.DialogResult]::Cancel) {
        #Pause
    }
    else {
        #Pause
    }



    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""
    Write-Host "  Script Execution End:" $(Get-ag_TimeStamp)
    Write-Host ""
    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""