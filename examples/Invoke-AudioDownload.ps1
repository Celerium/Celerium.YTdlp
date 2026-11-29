<#
    .SYNOPSIS
        Downloads a video as a mp3 with the highest quality settings using the Celerium.YTdlp module

    .DESCRIPTION
        The Invoke-AudioDownload script downloads the best audio of a video & converts
        it to a mp3 with the highest quality settings. The metadata & thumbnail are embedded
        in the mp3, files that already exist are not overwritten, & 12 fragments are
        downloaded concurrently.

        If yt-dlp is not installed it is installed using winget (Windows only) & when a
        newer stable version of yt-dlp exists it is updated before the download.

        This is the PowerShell equivalent of the yt-dlp command:
        yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s"

        In yt-dlp -N is the number of concurrent fragments (-n is the netrc option), -w is
        --no-overwrites, & -v is --verbose which is enabled with the -Verbose parameter of this script.

    .PARAMETER Url
        Defines the URL of the video to download

        Default value: https://www.youtube.com/watch?v=cE0wfjsybIQ

    .PARAMETER OutputPath
        Defines the directory the audio is saved to

        Default value: A Downloads folder next to this script

    .PARAMETER AudioFormat
        Defines the audio format to convert to

        Default value: mp3

    .PARAMETER SkipUpdate
        Defines if the check for a newer yt-dlp version should be skipped

    .EXAMPLE
        .\Invoke-AudioDownload.ps1

        Downloads the audio of the example video as a mp3 into a Downloads folder next to this script

    .EXAMPLE
        .\Invoke-AudioDownload.ps1 -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Music' -Verbose

        Downloads the audio as a mp3 into C:\Music & shows the yt-dlp debug output

    .NOTES
        N/A

    .INPUTS
        N/A

    .OUTPUTS
        System.IO.FileInfo

    .LINK
        https://github.com/yt-dlp/yt-dlp#post-processing-options

    .LINK
        https://github.com/Celerium/Celerium.YTdlp
#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1
<# #Requires -Modules @{ ModuleName='Celerium.YTdlp'; ModuleVersion='1.0.0' } #>

#Region     [ Parameters ]

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$Url = 'https://www.youtube.com/watch?v=cE0wfjsybIQ',

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath = (Join-Path -Path $PSScriptRoot -ChildPath 'Downloads'),

        [Parameter()]
        [ValidateSet('best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav')]
        [string]$AudioFormat = 'mp3',

        [Parameter()]
        [switch]$SkipUpdate
    )

#EndRegion  [ Parameters ]

    Write-Verbose ''
    Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
    Write-Verbose ''
    Write-Verbose " - (0/3) - $(Get-Date -Format MM-dd-HH:mm) - Setting up prerequisites"

#Region     [ Prerequisites ]

    $StepNumber = 1

    Import-Module Celerium.YTdlp -Verbose:$false

    try {

        $VersionInfo = Get-YTdlpVersion

        if ($VersionInfo.Status -eq 'NotInstalled') {
            Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Installing yt-dlp"
            $VersionInfo = Install-YTdlp
        }
        elseif ($VersionInfo.UpdateAvailable -and -not $SkipUpdate) {
            Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Updating yt-dlp [ $($VersionInfo.InstalledVersion) --> $($VersionInfo.LatestVersion) ]"
            $VersionInfo = Update-YTdlp
        }

    }
    catch {
        Write-Error $_
        exit 1
    }

    $StepNumber++

#EndRegion  [ Prerequisites ]

    Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Downloading the audio with yt-dlp [ $($VersionInfo.InstalledVersion) ]"
    $StepNumber++

#Region     [ Example Code ]

    if (-not (Test-Path -Path $OutputPath -PathType Container)) {
        New-Item -Path $OutputPath -ItemType Directory -Force > $null
    }

    #yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s"
    $SaveParameters = @{
        Url                 = $Url
        OutputPath          = $OutputPath
        AudioFormat         = $AudioFormat
        AudioQuality        = '0'
        OutputTemplate      = '%(title)s.%(ext)s'
        ConcurrentFragments = 12
        NoOverwrites        = $true
    }

    #Returns a file object for every audio file that was saved, -Verbose adds the yt-dlp --verbose option
    Save-YTdlpAudio @SaveParameters

#EndRegion  [ Example Code ]

    Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Done"

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
