function Save-YTdlpVideo {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Save-YTdlpVideo
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Downloads a video using the highest quality settings

.DESCRIPTION
    The Save-YTdlpVideo function downloads a video using the highest quality settings.

    The following yt-dlp options are used:
        --format "bestvideo*+bestaudio/best"
        --format-sort "res,fps,hdr,vcodec,acodec,br"
        --merge-output-format mkv
        --concurrent-fragments 12
        --embed-metadata --embed-chapters --embed-thumbnail --convert-thumbnails jpg

    FFmpeg is required to merge the video & audio streams, use Install-YTdlp to
    install yt-dlp along with FFmpeg using winget.

.PARAMETER Url
    One or more URLs of the videos to download

.PARAMETER OutputPath
    The directory files are saved to

    Default value: The current PowerShell location

.PARAMETER OutputTemplate
    The yt-dlp output filename template

    Default value: %(title)s.%(ext)s

.PARAMETER MergeOutputFormat
    Container used when video & audio streams are merged

    mkv supports every codec so it is the default to avoid re-encoding

    Default value: mkv

    Allowed values:
        'avi', 'flv', 'mkv', 'mov', 'mp4', 'webm'

.PARAMETER FormatSort
    Sort order used to pick the best format

    Default value: res,fps,hdr,vcodec,acodec,br

.PARAMETER ConcurrentFragments
    The number of fragments of a DASH/HLS video to download concurrently

    Default value: 12

.PARAMETER NoOverwrites
    Do not overwrite files that already exist

.PARAMETER NoPlaylist
    Download only the video if the URL refers to a video & a playlist

.PARAMETER EmbedSubtitles
    Embed subtitles in the file

.PARAMETER SubtitleLanguages
    The subtitle languages to download

    Example: en.*,ja

.PARAMETER CookiesFromBrowser
    The browser to load cookies from

    Example: firefox or chrome:Profile 1

.PARAMETER ExecutablePath
    Defines an explicit path to the yt-dlp executable

.PARAMETER FfmpegLocation
    The location of the ffmpeg binary or its directory

    Only needed when ffmpeg is not found on the PATH

.PARAMETER AdditionalArguments
    Any additional raw yt-dlp command line arguments

.EXAMPLE
    Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'

    Downloads the video using the highest settings into the current directory

.EXAMPLE
    Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Videos' -MergeOutputFormat mp4 -NoPlaylist

    Downloads the video, merges it into a mp4, & saves it to C:\Videos

.EXAMPLE
    'https://www.youtube.com/watch?v=cE0wfjsybIQ' | Save-YTdlpVideo -WhatIf

    Shows the yt-dlp command line that would be run without downloading anything

.INPUTS
    System.String

.OUTPUTS
    System.IO.FileInfo

.LINK
    https://github.com/yt-dlp/yt-dlp#format-selection

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [OutputType([System.IO.FileInfo])]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [Alias('Uri')]
        [string[]]$Url,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputTemplate = '%(title)s.%(ext)s',

        [Parameter(Mandatory = $false)]
        [ValidateSet('avi', 'flv', 'mkv', 'mov', 'mp4', 'webm')]
        [string]$MergeOutputFormat = 'mkv',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$FormatSort = 'res,fps,hdr,vcodec,acodec,br',

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 64)]
        [int]$ConcurrentFragments = 12,

        [Parameter(Mandatory = $false)]
        [switch]$NoOverwrites,

        [Parameter(Mandatory = $false)]
        [switch]$NoPlaylist,

        [Parameter(Mandatory = $false)]
        [switch]$EmbedSubtitles,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SubtitleLanguages,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$CookiesFromBrowser,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ExecutablePath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$FfmpegLocation,

        [Parameter(Mandatory = $false)]
        [string[]]$AdditionalArguments
    )

    process {

        $InvokeParameter = @{
            Url                 = $Url
            Format              = 'bestvideo*+bestaudio/best'
            FormatSort          = $FormatSort
            MergeOutputFormat   = $MergeOutputFormat
            OutputTemplate      = $OutputTemplate
            ConcurrentFragments = $ConcurrentFragments
            EmbedMetadata       = $true
            EmbedChapters       = $true
            EmbedThumbnail      = $true
            ConvertThumbnails   = 'jpg'
            PassThru            = $true
        }

        $OptionalParameters = 'OutputPath', 'NoOverwrites', 'NoPlaylist', 'EmbedSubtitles', 'SubtitleLanguages', 'CookiesFromBrowser', 'ExecutablePath', 'FfmpegLocation', 'AdditionalArguments', 'InformationAction'
        foreach ($Name in $OptionalParameters) {
            if ($PSBoundParameters.ContainsKey($Name)) { $InvokeParameter[$Name] = $PSBoundParameters[$Name] }
        }

        if ($PSCmdlet.ShouldProcess(($Url -join ', '), 'Download the highest quality video')) {
            Invoke-YTdlp @InvokeParameter -Confirm:$false
        }

    }

}
