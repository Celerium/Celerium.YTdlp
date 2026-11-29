function Invoke-YTdlpProcess {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-YTdlpProcess
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Runs an executable & streams its output

.DESCRIPTION
    The Invoke-YTdlpProcess function runs an executable using System.Diagnostics.Process
    so that the behavior is identical in Windows PowerShell 5.1 & PowerShell 7+ on
    Windows, Linux, & macOS.

    - Output is read as UTF-8 so non-ASCII video titles are not corrupted
    - Standard output is streamed as it arrives, either to the information stream or to the pipeline
    - Standard error is converted to warning, verbose, & error messages
    - A non-zero exit code throws an error

    The information stream is only visible when $InformationPreference is Continue,
    Invoke-YTdlp sets it unless -InformationAction is supplied by the caller.

.PARAMETER FilePath
    The full path to the executable to run

.PARAMETER ArgumentList
    The arguments to pass to the executable

.PARAMETER CaptureOutput
    Returns the standard output lines to the pipeline instead of writing them to the information stream

.PARAMETER IgnoreExitCode
    Defines exit codes which should not be treated as an error

.EXAMPLE
    Invoke-YTdlpProcess -FilePath 'C:\yt-dlp.exe' -ArgumentList '--version' -CaptureOutput

    Runs yt-dlp --version & returns the output

.INPUTS
    N/A

.OUTPUTS
    System.String

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$FilePath,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$ArgumentList = @(),

        [Parameter(Mandatory = $false)]
        [switch]$CaptureOutput,

        [Parameter(Mandatory = $false)]
        [int[]]$IgnoreExitCode = @()
    )

    $StartInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $StartInfo.FileName               = $FilePath
    $StartInfo.Arguments              = ConvertTo-YTdlpArgumentString -Argument $ArgumentList
    $StartInfo.UseShellExecute        = $false
    $StartInfo.CreateNoWindow         = $true
    $StartInfo.RedirectStandardOutput = $true
    $StartInfo.RedirectStandardError  = $true
    $StartInfo.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $StartInfo.StandardErrorEncoding  = [System.Text.UTF8Encoding]::new($false)

    Write-Verbose "Running [ $FilePath $($StartInfo.Arguments) ]"

    $Process = [System.Diagnostics.Process]::new()
    $Process.StartInfo = $StartInfo

    $ErrorLines = [System.Collections.Generic.List[string]]::new()
    $Started    = $false

    try {

        $Started = $Process.Start()

        #Polling both streams avoids deadlocks & script blocks running on threads without a runspace
        $OutTask = $Process.StandardOutput.ReadLineAsync()
        $ErrTask = $Process.StandardError.ReadLineAsync()

        while ($null -ne $OutTask -or $null -ne $ErrTask) {

            $Idle = $true

            if ($null -ne $OutTask -and $OutTask.IsCompleted) {

                $Idle = $false
                $Line = $OutTask.Result

                if ($null -eq $Line) {
                    $OutTask = $null
                }
                else {
                    if ($CaptureOutput) { $Line } else { Write-Information -MessageData $Line }
                    $OutTask = $Process.StandardOutput.ReadLineAsync()
                }

            }

            if ($null -ne $ErrTask -and $ErrTask.IsCompleted) {

                $Idle = $false
                $Line = $ErrTask.Result

                if ($null -eq $Line) {
                    $ErrTask = $null
                }
                else {

                    switch -Regex ($Line) {
                        '^ERROR:'   { $ErrorLines.Add(($Line -replace '^ERROR:\s*', '')) }
                        '^WARNING:' { Write-Warning ($Line -replace '^WARNING:\s*', '') }
                        default     { Write-Verbose $Line }
                    }

                    $ErrTask = $Process.StandardError.ReadLineAsync()

                }

            }

            if ($Idle) { Start-Sleep -Milliseconds 20 }

        }

        $Process.WaitForExit()
        $ExitCode = $Process.ExitCode

    }
    finally {

        if ($Started -and -not $Process.HasExited) {
            $Process.Kill()
        }
        $Process.Dispose()

    }

    if ($ExitCode -ne 0 -and $ExitCode -notin $IgnoreExitCode) {

        $Message = "The process [ $(Split-Path -Path $FilePath -Leaf) ] exited with code [ $ExitCode ]"
        if ($ErrorLines.Count -gt 0) {
            $Message = "$Message : $($ErrorLines -join ' | ')"
        }

        throw $Message

    }

}
