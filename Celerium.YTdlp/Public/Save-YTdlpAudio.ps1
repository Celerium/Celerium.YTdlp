function Save-YTdlpAudio {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Save-YTdlpAudio
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Downloads a video as an audio file using the highest quality settings

.DESCRIPTION
    The Save-YTdlpAudio function downloads the best available audio of a video &
    converts it to an audio format such as mp3 using the highest quality settings.

    The following yt-dlp options are used:
        --format "bestaudio/best"
        --extract-audio --audio-format mp3 --audio-quality 0
        --concurrent-fragments 12
        --embed-metadata --embed-thumbnail --convert-thumbnails jpg

    FFmpeg is required to convert the audio, use Install-YTdlp to
    install yt-dlp along with FFmpeg using winget.

.PARAMETER Url
    One or more URLs of the videos to download

.PARAMETER OutputPath
    The directory files are saved to

    Default value: The current PowerShell location

.PARAMETER OutputTemplate
    The yt-dlp output filename template

    Default value: %(title)s.%(ext)s

.PARAMETER AudioFormat
    The audio format to convert to

    Default value: mp3

    Allowed values:
        'best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav'

.PARAMETER AudioQuality
    A value from 0 (best) to 10 (worst) for variable bitrate, or a bitrate such as 320K

    Default value: 0

.PARAMETER ConcurrentFragments
    The number of fragments of a DASH/HLS video to download concurrently

    Default value: 12

.PARAMETER NoOverwrites
    Do not overwrite files that already exist

.PARAMETER NoPlaylist
    Download only the video if the URL refers to a video & a playlist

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
    Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'

    Downloads the audio of the video as the highest quality mp3 into the current directory

.EXAMPLE
    Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -AudioFormat flac -OutputPath 'C:\Music' -NoOverwrites -Verbose

    Downloads the audio as a flac file, saves it to C:\Music, & skips files that already exist

.EXAMPLE
    'https://www.youtube.com/watch?v=cE0wfjsybIQ' | Save-YTdlpAudio -WhatIf

    Shows the yt-dlp command line that would be run without downloading anything

.INPUTS
    System.String

.OUTPUTS
    System.IO.FileInfo

.LINK
    https://github.com/yt-dlp/yt-dlp#post-processing-options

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
        [ValidateSet('best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav')]
        [string]$AudioFormat = 'mp3',

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^(10|[0-9])$|^\d+[kK]$')]
        [string]$AudioQuality = '0',

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 64)]
        [int]$ConcurrentFragments = 12,

        [Parameter(Mandatory = $false)]
        [switch]$NoOverwrites,

        [Parameter(Mandatory = $false)]
        [switch]$NoPlaylist,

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
            Format              = 'bestaudio/best'
            ExtractAudio        = $true
            AudioFormat         = $AudioFormat
            AudioQuality        = $AudioQuality
            OutputTemplate      = $OutputTemplate
            ConcurrentFragments = $ConcurrentFragments
            EmbedMetadata       = $true
            EmbedThumbnail      = $true
            ConvertThumbnails   = 'jpg'
            PassThru            = $true
        }

        $OptionalParameters = 'OutputPath', 'NoOverwrites', 'NoPlaylist', 'CookiesFromBrowser', 'ExecutablePath', 'FfmpegLocation', 'AdditionalArguments', 'InformationAction'
        foreach ($Name in $OptionalParameters) {
            if ($PSBoundParameters.ContainsKey($Name)) { $InvokeParameter[$Name] = $PSBoundParameters[$Name] }
        }

        if ($PSCmdlet.ShouldProcess(($Url -join ', '), 'Download the highest quality audio')) {
            Invoke-YTdlp @InvokeParameter -Confirm:$false
        }

    }

}
