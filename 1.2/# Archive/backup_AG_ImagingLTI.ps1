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
        See "exitcodes.json" for the defined exit codes.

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
        Import-Module -Name ".\modules\initialize.psm1"

    # Script Information
        $Script_Timestamp_Start     = Get-ag_TimeStamp
        $Script_Start_DateTimeObject= (Get-Date).ToUniversalTime()
        $Script_Start_DateUTC       = $Script_Start_DateTimeObject.ToString("yyyy-MM-dd")
        $Script_Start_TimeUTC       = $Script_Start_DateTimeObject.ToString("HH:mm:ssZ")
        $Script_Start_UnixEquinox   = (New-TimeSpan -Start (Get-Date "01/01/1970") -End $Script_Start_DateTimeObject).TotalSeconds

    # # User Information
        $User_SecurityObject        = Invoke-Expression $Config_Initialize.environment.user -ErrorAction Stop

    # Paths
        $Path_OutputFolder          = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.environment.path)
        $Path_Assets                = $Config_Initialize.script.folders.assets
        $Path_Bin                   = $Config_Initialize.script.folders.bin
        $Path_Configs               = $Config_Initialize.script.folders.configs
        $Path_Modules               = $Config_Initialize.script.folders.modules
        
    # Logging
        $Log_Folder                 = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.logging.path)
        #$Log_Name                   = $Config_Initialize.logging.filename
        $Log_Name                   = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.logging.filename)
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
            Exit 1101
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
        Write-Host "    Note: All times are in UTC Format"
        Write-Host ""
        Write-Host "    Start Date:       " $Script_Start_DateUTC
        Write-Host "    Start Time:       " $Script_Start_TimeUTC
        Write-Host "    Start Time (Unix):" $Script_Start_UnixEquinox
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

    Write-Host "  Import Content"

    # Import PowerShell Modules
        Write-Host "    - PowerShell Modules"
        
        foreach ($File in (Get-ChildItem -Path $Path_Modules -Recurse | Where-Object -FilterScript { $_.Extension -eq ".psm1" })) {
            # Try/Catch
                try {
                    Import-Module -Name $($Path_Modules + "\" + $File.Name) -Force -ErrorAction Stop
                    Write-Host "        $($File.Name): Success"
                }
                catch {
                    Write-Host "        $($File.Name): Failed to Import PowerShell Module"
                    Write-Host "            $($PSItem.Exception.Message)"
                    Exit 1201
                }
        }

    # Import JSON Config Files
        Write-Host "    - JSON Config Files"

        foreach ($File in (Get-ChildItem -Path $Path_Configs -Recurse | Where-Object -FilterScript { $_.Extension -eq ".json" })) {
            # Try/Catch
                try {
                    $Variable_Name = "Config_" + $File.BaseName
                    $Variable_Value = Get-Content -Path $($Path_Configs + "\" + $File.Name) -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop

                    New-Variable -Name $Variable_Name -Value $Variable_Value -Force -ErrorAction Stop
                    Write-Host "        $($File.Name): Success"
                    Write-Host "            Variable Name: $($Variable_Name)"
                }
                catch {
                    Write-Host "        $($File.Name): Failed to Import JSON Config File"
                    Write-Host "            $($PSItem.Exception.Message)"
                    Exit 1202
                }
        }

    Write-Host ""

#EndRegion Import Content
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize MECM Environment
---------------------------------------------------------------------------------------------------------------------------------------------
    Validate and initialize the MECM Environment and COM Objects
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Initialize MECM Environment"

    # Confirm Task Sequence Environment
        Write-Host "    - Confirm Task Sequence Environment"

        try {
            $MECM_TaskSequenceRunning = Confirm-MECM_InTaskSequence -ErrorAction Stop

            if ($MECM_TaskSequenceRunning -eq $true) {
                Write-Host "        Status: Running"
            }
            elseif ($MECM_TaskSequenceRunning -eq $false) {
                Write-Host "        Status: Not Running"
            }
            else {
                Write-Host "        Error: Failed to confirm Task Sequence Environment"
                Exit 1301
            }
        }
        catch {
            Write-Host "        Error: Failed to confirm Task Sequence Environment"
            Write-Host "            $($PSItem.Exception.Message)"
            Exit 1301
        }

    # Create TSEnvironment COM Object
        Write-Host "    - Create TSEnvironment COM Object"

        if ($MECM_TaskSequenceRunning -eq $true) {
            $MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
            Write-Host "        Status: Success"
        }
        elseif ($MECM_TaskSequenceRunning -eq $false) {
            Write-Host "        Status: Skipped. Task Sequence not running."
        }
        else {
            Write-Host "        Error: Unknown error occurred during MECM Task Sequence Environment Steps"
            Exit 1300
        }

    # Close TSProgressUI Window
        Write-Host "    - Close TSProgressUI Window"

        if ($MECM_TaskSequenceRunning -eq $true) {
            try {
                Stop-MECM_TSProgressUI -ErrorAction Stop
                Write-Host "        Status: Success"
            }
            catch {
                Write-Host "        Error: Failed to stop TSProgressUI window"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1303
            }

        }
        elseif ($MECM_TaskSequenceRunning -eq $false) {
            Write-Host "        Status: Skipped. Task Sequence not running."
        }
        else {
            Write-Host "        Error: Unknown error occurred during MECM Task Sequence Environment Steps"
            Exit 1303
        }

    Write-Host ""

#EndRegion Initialize MECM Environment
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Windows Form
---------------------------------------------------------------------------------------------------------------------------------------------
    Prepare and present the Windows Form.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Windows Form"

    # Present the Windows Form On Screen
        Write-Host "    - Present the Windows Form On Screen"

        Show-ag_Form | Out-Null

        Write-Host "        Button Choice: $($Return_ButtonChoice)"

    # Return User Input
        Write-Host "    - Return User Input"

        foreach ($Item in (Get-Variable -Name "AG_Field_*Input_Control")) {
            switch (Get-Variable -Name "AG_Field_$($Item.Value.Name)_Type" -ValueOnly) {
                'System.Windows.Forms.TextBox' { 
                    Write-Host "        $($Item.Value.name): $($Item.Value.text)"
                }
                'System.Windows.Forms.ComboBox' {
                    Write-Host "        $($Item.Value.name): $($Item.Value.SelectedItem)"
                }
                'System.Windows.Forms.CheckBox' {
                    Write-Host "        $($Item.Value.name): $($Item.Value.Checked)"
                }
                Default {
                    Write-Host "        $($Item.Value.name): $($Item.Value.text)"
                }
            }
        }

    Write-Host ""

#EndRegion Windows Form
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Configure MECM Environment
---------------------------------------------------------------------------------------------------------------------------------------------
    Configure the MECM Environment and prepare it for imaging.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Configure MECM Environment"

    # Set Task Sequence Variables
        Write-Host "    - Set Task Sequence Variables"

        try {
            if (($MECM_TaskSequenceRunning -eq $true) -or ($Config_Initialize.debugging.enabled -eq $true) ) {
                foreach ($Item in $Config_fields.psobject.properties) {
                    # Set Variables
                        $MECM_Continue = $true
    
                    # Iterate Through Fields
                        Write-Host "        $($Item.Name)"
    
                    # Determine if MECM Configuration is Enabled
                        if ($Item.Value.mecm.enabled -eq $false) {
                            Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                            $MECM_Continue = $false
                        }
                        elseif ($Item.Value.mecm.enabled -in "",$null) {
                            Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                            $MECM_Continue = $false
                        }
                        elseif ($Item.Value.mecm.enabled -eq $true) {
                            Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                            $MECM_Continue = $true
                        }
                        else {
                            Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                            Write-Host "            Error: An invalid value was found in the MECM Enabled field"
                            Exit 1308
                        }
    
                    # Determine if Variable Name is Set
                        if ($MECM_Continue -eq $true) {
                            if ($Item.Value.mecm.tsvariablename -notin "",$null) {
                                Write-Host "            TS Variable Name: $($Item.Value.mecm.tsvariablename)"

                                $Field_Type = Get-Variable -Name "AG_Field_$($Item.Name)_Type" -ValueOnly
                                $MECM_TSVariable_Value = Get-Variable -Name "AG_Field_$($Item.Name)_control" -ValueOnly

                                switch ($Field_Type) {
                                    'System.Windows.Forms.TextBox' {
                                        Write-Host "            Value: $($MECM_TSVariable_Value.Text)"
                                    }
                                    'System.Windows.Forms.ComboBox' {
                                        Write-Host "            Value: $($MECM_TSVariable_Value.SelectedItem)"
                                    }
                                    'System.Windows.Forms.CheckBox' {
                                        Write-Host "            Value: $($MECM_TSVariable_Value.Checked)"
                                    }
                                    Default {
                                        Write-Host "            Value: $($MECM_TSVariable_Value.Text)"
                                    }
                                }

                                $MECM_Continue = $true
                            }
                            elseif ($Item.Value.mecm.tsvariablename -in "",$null) {
                                Write-Host "            TS Variable Name: Value Not Found"
                                Write-Host "            Error: A value was not found in the TS Variable Name field"
                                Exit 1309
                            }
                            else {
                                Write-Host "            TS Variable Name: $($Item.Value.mecm.tsvariablename)"
                                Write-Host "            Error: An invalid value was found in the MECM TSVariableName field"
                                Exit 1310
                            }
                        }
                        else {
                            Write-Host "            Status: Not Processed"
                        }


                    # Set TSVariable Unless Disabled Using mecm.json Configuration Setting
                        if (($MECM_Continue -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $true)) {
                            switch ($Field_Type) {
                                'System.Windows.Forms.TextBox' {
                                    Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Text -ErrorAction Stop
                                    Write-Host "            Status: Success"
                                }
                                'System.Windows.Forms.ComboBox' {
                                    Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.SelectedItem -ErrorAction Stop
                                    Write-Host "            Status: Success"
                                }
                                'System.Windows.Forms.CheckBox' {
                                    Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Checked -ErrorAction Stop
                                    Write-Host "            Status: Success"
                                }
                                Default {
                                    Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Text -ErrorAction Stop
                                    Write-Host "            Status: Success"
                                }
                            }
                        }
                        elseif (($MECM_Continue -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $false)) {
                            Write-Host "            Status: Skipping becuase Task Sequence interaction is disabled in the mecm.json file."
                        }























                }
            }
            elseif ($MECM_TaskSequenceRunning -eq $false) {
                Write-Host "        Status: Skipping due to MECM Task Sequence Environment not running"
            }
            else {
                Write-Host "        Error: Failed to perform the Set Task Sequence Variables steps for the form input"
                Exit 1307
            }
        }
        catch {
            Write-Host "        Error: Failed to perform the Set Task Sequence Variables steps for the form input"
            Write-Host "            $($PSItem.Exception.Message)"
            Exit 1307
        }

    Write-Host ""

#EndRegion Set Task Sequence Variables
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Output Log Footer
---------------------------------------------------------------------------------------------------------------------------------------------
    Outputs footer information and data to the SMSTS.log file for auditing and troubleshooting.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    # Get Data
        $Script_Stop_DateTimeObject = (Get-Date).ToUniversalTime()
        $Script_Stop_DateUTC        = $Script_Stop_DateTimeObject.ToString("yyyy-MM-dd")
        $Script_Stop_TimeUTC        = $Script_Stop_DateTimeObject.ToString("HH:mm:ssZ")
        $Script_Stop_UnixEquinox    = (New-TimeSpan -Start (Get-Date "01/01/1970") -End $Script_Stop_DateTimeObject).TotalSeconds
        $Script_Execution_Duration  = (New-TimeSpan -Start $Script_Start_DateTimeObject -End $Script_Stop_DateTimeObject)

    Write-Host "------------------------------------------------------------------------------"
    Write-Host "    Stop Date:       " $Script_Stop_DateUTC
    Write-Host "    Stop Time:       " $Script_Stop_TimeUTC
    Write-Host "    Stop Time (Unix):" $Script_Stop_UnixEquinox
    Write-Host "    Duration:         $($Script_Execution_Duration.Days) days $($Script_Execution_Duration.Hours) hours $($Script_Execution_Duration.Minutes) minutes $($Script_Execution_Duration.Seconds) seconds $($Script_Execution_Duration.Milliseconds) milliseconds"
    Write-Host "------------------------------------------------------------------------------"
    Write-Host "  End Script"
    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""

    # Stop Log Transcript
        Stop-Transcript

    # Exit Script
        Exit 0

#EndRegion Output Log Footer
<# --------------------------------------------------------------------------------------------------------------------------------------- #>
