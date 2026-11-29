function Get-YTdlpVersion {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-YTdlpVersion
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Compares the local yt-dlp version to the latest stable version

.DESCRIPTION
    The Get-YTdlpVersion function gets the version of the locally installed yt-dlp,
    gets the version of the latest stable yt-dlp release from GitHub, & compares them.

    The status property will be one of:
        NotInstalled    - yt-dlp could not be found
        UpToDate        - The local version is the same as, or newer than, the latest stable release
        UpdateAvailable - A newer stable release is available
        Unknown         - The versions could not be compared, for example when offline

.PARAMETER ExecutablePath
    Defines an explicit path to the yt-dlp executable

    By default yt-dlp is found using the PATH & the default winget locations

.PARAMETER SkipOnlineCheck
    Only get the local version & do not contact GitHub

.EXAMPLE
    Get-YTdlpVersion

    Returns the installed version, the latest stable version, & whether an update is available

.EXAMPLE
    (Get-YTdlpVersion).UpdateAvailable

    Returns true if a newer stable version of yt-dlp has been released

.EXAMPLE
    Get-YTdlpVersion -SkipOnlineCheck

    Returns only the local version information without contacting GitHub

.INPUTS
    N/A

.OUTPUTS
    Celerium.YTdlp.Version

.LINK
    https://github.com/yt-dlp/yt-dlp/releases/latest

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding()]
    [OutputType('Celerium.YTdlp.Version')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ExecutablePath,

        [Parameter(Mandatory = $false)]
        [switch]$SkipOnlineCheck
    )

    $ExecutableParameter = @{}
    if ($ExecutablePath) { $ExecutableParameter['Path'] = $ExecutablePath }

    $Path = Get-YTdlpExecutable @ExecutableParameter

    $InstalledVersion = $null
    if ($Path) {
        $InstalledVersion = (Invoke-YTdlpProcess -FilePath $Path -ArgumentList '--version' -CaptureOutput | Select-Object -First 1).Trim()
    }

    $LatestVersion = $null
    $ReleaseUrl    = $null

    if (-not $SkipOnlineCheck) {

        try {
            $Release       = Get-YTdlpLatestRelease
            $LatestVersion = $Release.Version
            $ReleaseUrl    = $Release.Url
        }
        catch {
            Write-Warning "Unable to check for the latest yt-dlp version - $($_.Exception.Message)"
        }

    }

    $Status          = 'Unknown'
    $UpdateAvailable = $false

    if (-not $Path) {
        $Status = 'NotInstalled'
    }
    else {

        $Installed = $null
        $Latest    = $null

        if ([version]::TryParse($InstalledVersion, [ref]$Installed) -and [version]::TryParse($LatestVersion, [ref]$Latest)) {

            if ($Installed -lt $Latest) {
                $Status          = 'UpdateAvailable'
                $UpdateAvailable = $true
            }
            else {
                $Status = 'UpToDate'
            }

        }

    }

    [pscustomobject]@{
        PSTypeName       = 'Celerium.YTdlp.Version'
        InstalledVersion = $InstalledVersion
        LatestVersion    = $LatestVersion
        UpdateAvailable  = $UpdateAvailable
        Status           = $Status
        Path             = $Path
        ReleaseUrl       = $ReleaseUrl
    }

}
