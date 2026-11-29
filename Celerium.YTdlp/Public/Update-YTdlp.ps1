function Update-YTdlp {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-YTdlp
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Updates yt-dlp to the latest stable version

.DESCRIPTION
    The Update-YTdlp function compares the local yt-dlp version to the latest stable
    release on GitHub & updates the local installation when a newer version exists.

    Update methods:
        Winget     - Uses [ winget upgrade ] (default on Windows)
        SelfUpdate - Uses [ yt-dlp --update-to stable ] (default on Linux & macOS)

    The winget repository is updated by a community process & can trail a GitHub release
    by a few hours. When that happens a warning is shown & the update can be run again later.

.PARAMETER ExecutablePath
    Defines an explicit path to the yt-dlp executable

.PARAMETER Method
    Defines how yt-dlp is updated

    Default value: Auto

    Allowed values:
        'Auto', 'Winget', 'SelfUpdate'

.PARAMETER Force
    Run the update even if the local version is already the latest stable version

.EXAMPLE
    Update-YTdlp

    Updates yt-dlp only if a newer stable version has been released

.EXAMPLE
    Update-YTdlp -Method SelfUpdate

    Updates yt-dlp using its built-in updater

.EXAMPLE
    Update-YTdlp -WhatIf

    Shows what would happen without updating anything

.INPUTS
    N/A

.OUTPUTS
    Celerium.YTdlp.Version

.LINK
    https://github.com/yt-dlp/yt-dlp#update

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [OutputType('Celerium.YTdlp.Version')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ExecutablePath,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Auto', 'Winget', 'SelfUpdate')]
        [string]$Method = 'Auto',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    $VersionParameter = @{}
    if ($ExecutablePath) { $VersionParameter['ExecutablePath'] = $ExecutablePath }

    $Current = Get-YTdlpVersion @VersionParameter

    if ($Current.Status -eq 'NotInstalled') {
        throw 'yt-dlp is not installed. Run Install-YTdlp first'
    }

    if ($Current.Status -eq 'UpToDate' -and -not $Force) {
        Write-Verbose "yt-dlp [ $($Current.InstalledVersion) ] is already the latest stable version"
        return $Current
    }

    if ($Method -eq 'Auto') {
        if ($IsWindows -or $PSEdition -eq 'Desktop') { $Method = 'Winget' } else { $Method = 'SelfUpdate' }
    }

    if ($PSCmdlet.ShouldProcess("yt-dlp [ $($Current.InstalledVersion) --> $($Current.LatestVersion) ]", "Update using $Method")) {

        switch ($Method) {

            'Winget' {

                $WingetArguments = @(
                    'upgrade'
                    '--id', 'yt-dlp.yt-dlp'
                    '--exact'
                    '--source', 'winget'
                    '--silent'
                    '--accept-package-agreements'
                    '--accept-source-agreements'
                )

                if ($Force) { $WingetArguments += '--force' }

                $ExitCode = Invoke-YTdlpWinget -ArgumentList $WingetArguments

                #-1978335189 = no applicable update found
                if ($ExitCode -ne 0 -and $ExitCode -ne -1978335189) {
                    throw "winget failed to update yt-dlp with exit code [ $ExitCode ]"
                }

            }

            'SelfUpdate' {
                Invoke-YTdlpProcess -FilePath $Current.Path -ArgumentList '--update-to', 'stable'
            }

        }

        $Updated = Get-YTdlpVersion @VersionParameter

        if ($Updated.UpdateAvailable) {
            Write-Warning "yt-dlp is [ $($Updated.InstalledVersion) ] but [ $($Updated.LatestVersion) ] is available. The $Method source may not have published the latest release yet, try again later"
        }

        $Updated

    }

}
