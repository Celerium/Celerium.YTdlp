function Install-YTdlp {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Install-YTdlp
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Installs yt-dlp using winget

.DESCRIPTION
    The Install-YTdlp function installs yt-dlp using the Windows Package Manager (winget)
    package [ yt-dlp.yt-dlp ].

    The winget package declares FFmpeg & Deno as dependencies so they are installed
    alongside yt-dlp. FFmpeg is required to merge video & audio streams, convert audio,
    & embed metadata. A JavaScript runtime is required by some sites.

    winget is only available on Windows. On Linux & macOS install yt-dlp with the package
    manager of the platform, for example [ brew install yt-dlp ].

    The current session PATH is not always updated by winget, the module also searches
    the default winget locations so the other functions work immediately after install.

.PARAMETER Force
    Reinstall yt-dlp even if it is already installed

.EXAMPLE
    Install-YTdlp

    Installs yt-dlp using winget if it is not already installed

.EXAMPLE
    Install-YTdlp -Force -Verbose

    Reinstalls yt-dlp using winget & shows the winget command that is run

.EXAMPLE
    Install-YTdlp -WhatIf

    Shows what would happen without installing anything

.INPUTS
    N/A

.OUTPUTS
    Celerium.YTdlp.Version

.LINK
    https://github.com/yt-dlp/yt-dlp/wiki/Installation

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [OutputType('Celerium.YTdlp.Version')]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

    if (-not ($IsWindows -or $PSEdition -eq 'Desktop')) {
        throw 'Install-YTdlp uses winget which is only available on Windows. Install yt-dlp with your package manager, for example [ brew install yt-dlp ], see https://github.com/yt-dlp/yt-dlp/wiki/Installation'
    }

    $Current = Get-YTdlpVersion -SkipOnlineCheck

    if ($Current.Path -and -not $Force) {
        Write-Verbose "yt-dlp [ $($Current.InstalledVersion) ] is already installed at [ $($Current.Path) ]. Use -Force to reinstall"
        return $Current
    }

    $WingetArguments = @(
        'install'
        '--id', 'yt-dlp.yt-dlp'
        '--exact'
        '--source', 'winget'
        '--silent'
        '--accept-package-agreements'
        '--accept-source-agreements'
    )

    if ($Force) { $WingetArguments += '--force' }

    if ($PSCmdlet.ShouldProcess('yt-dlp.yt-dlp', 'Install with winget')) {

        $ExitCode = Invoke-YTdlpWinget -ArgumentList $WingetArguments

        #-1978335135 = package already installed
        if ($ExitCode -ne 0 -and $ExitCode -ne -1978335135) {
            throw "winget failed to install yt-dlp with exit code [ $ExitCode ]"
        }

        Get-YTdlpVersion

    }

}
