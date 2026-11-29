function Invoke-YTdlpWinget {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-YTdlpWinget
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Runs the Windows Package Manager (winget)

.DESCRIPTION
    The Invoke-YTdlpWinget function runs winget with the supplied arguments & returns
    the exit code. winget is only available on Windows so an error is thrown on
    any other platform or if winget is not installed.

    These winget exit codes are not treated as failures by callers:
        -1978335189 (0x8A15002B) - No applicable update found
        -1978335135 (0x8A150061) - Package already installed

.PARAMETER ArgumentList
    The arguments to pass to winget

.EXAMPLE
    Invoke-YTdlpWinget -ArgumentList 'install', '--id', 'yt-dlp.yt-dlp', '--exact'

    Installs yt-dlp using winget & returns the winget exit code

.INPUTS
    N/A

.OUTPUTS
    System.Int32

.LINK
    https://learn.microsoft.com/en-us/windows/package-manager/winget/
#>

    [CmdletBinding()]
    [OutputType([int])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$ArgumentList
    )

    if (-not ($IsWindows -or $PSEdition -eq 'Desktop')) {
        throw 'winget is only available on Windows'
    }

    $Winget = Get-Command -Name 'winget' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $Winget) {
        throw 'winget was not found. Install the Windows App Installer from the Microsoft Store or https://aka.ms/getwinget'
    }

    Write-Verbose "Running [ winget $($ArgumentList -join ' ') ]"

    & $Winget.Source @ArgumentList | Out-Host

    $LASTEXITCODE

}
