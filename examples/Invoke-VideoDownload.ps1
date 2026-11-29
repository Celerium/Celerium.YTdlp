<#
    .SYNOPSIS
        Downloads a video with the highest quality settings using the Celerium.YTdlp module

    .DESCRIPTION
        The Invoke-VideoDownload script downloads a video using the highest quality settings.

        The best video & best audio streams are downloaded, merged into a single mkv file, &
        the metadata, chapters, & thumbnail are embedded into the file.

        If yt-dlp is not installed it is installed using winget (Windows only) & when a
        newer stable version of yt-dlp exists it is updated before the download.

        This is the PowerShell equivalent of:
        yt-dlp $Url -f "bestvideo*+bestaudio/best" -S "res,fps,hdr,vcodec,acodec,br" --merge-output-format mkv -N 12 --embed-metadata --embed-chapters --embed-thumbnail -o "%(title)s.%(ext)s"

    .PARAMETER Url
        Defines the URL of the video to download

        Default value: https://www.youtube.com/watch?v=cE0wfjsybIQ

    .PARAMETER OutputPath
        Defines the directory the video is saved to

        Default value: A Downloads folder next to this script

    .PARAMETER MergeOutputFormat
        Defines the container of the downloaded video

        mkv supports every codec so no re-encoding is needed, use mp4 for the best device compatibility

        Default value: mkv

    .PARAMETER SkipUpdate
        Defines if the check for a newer yt-dlp version should be skipped

    .EXAMPLE
        .\Invoke-VideoDownload.ps1

        Downloads the example video with the highest settings into a Downloads folder next to this script

    .EXAMPLE
        .\Invoke-VideoDownload.ps1 -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Videos' -MergeOutputFormat mp4 -Verbose

        Downloads the video as a mp4 into C:\Videos & shows the yt-dlp debug output

    .NOTES
        N/A

    .INPUTS
        N/A

    .OUTPUTS
        System.IO.FileInfo

    .LINK
        https://github.com/yt-dlp/yt-dlp#format-selection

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
        [ValidateSet('avi', 'flv', 'mkv', 'mov', 'mp4', 'webm')]
        [string]$MergeOutputFormat = 'mkv',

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

    Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Downloading the video with yt-dlp [ $($VersionInfo.InstalledVersion) ]"
    $StepNumber++

#Region     [ Example Code ]

    if (-not (Test-Path -Path $OutputPath -PathType Container)) {
        New-Item -Path $OutputPath -ItemType Directory -Force > $null
    }

    $SaveParameters = @{
        Url                 = $Url
        OutputPath          = $OutputPath
        MergeOutputFormat   = $MergeOutputFormat
        OutputTemplate      = '%(title)s.%(ext)s'
        ConcurrentFragments = 12
    }

    #Returns a file object for every video that was saved
    Save-YTdlpVideo @SaveParameters

#EndRegion  [ Example Code ]

    Write-Verbose " - ($StepNumber/3) - $(Get-Date -Format MM-dd-HH:mm) - Done"

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''
