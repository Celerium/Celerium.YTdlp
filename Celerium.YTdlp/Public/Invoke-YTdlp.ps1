function Invoke-YTdlp {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-YTdlp
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Runs yt-dlp with PowerShell parameters

.DESCRIPTION
    The Invoke-YTdlp function is the core wrapper around the yt-dlp command line
    tool. The most commonly used yt-dlp options are exposed as PowerShell parameters &
    any other option can be supplied with the -AdditionalArguments parameter.

    - Progress is written to the information stream, use -Quiet to hide it
    - Using -Verbose adds the yt-dlp --verbose option
    - A non-zero yt-dlp exit code throws an error
    - Relative paths are resolved against the current PowerShell location
    - URLs are always passed after [ -- ] so a URL can never be treated as an option

    The Save-YTdlpVideo & Save-YTdlpAudio functions use this function with
    pre-configured highest quality settings.

.PARAMETER Url
    One or more URLs (or yt-dlp search strings such as ytsearch:) to process

.PARAMETER ExecutablePath
    Defines an explicit path to the yt-dlp executable

.PARAMETER Format
    Video format selection

    Example: bestvideo*+bestaudio/best

.PARAMETER FormatSort
    Sort order used to pick the best format

    Example: res,fps,hdr,vcodec,acodec,br

.PARAMETER MergeOutputFormat
    Container used when video & audio streams are merged

    Allowed values:
        'avi', 'flv', 'mkv', 'mov', 'mp4', 'webm'

.PARAMETER RemuxVideo
    Remux the video into another container if necessary

    Example: mp4

.PARAMETER ExtractAudio
    Convert the video to an audio only file

.PARAMETER AudioFormat
    Audio format used when -ExtractAudio is set

    Allowed values:
        'best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav'

.PARAMETER AudioQuality
    Audio quality used when -ExtractAudio is set

    A value from 0 (best) to 10 (worst) for variable bitrate, or a bitrate such as 128K

.PARAMETER OutputTemplate
    The yt-dlp output filename template

    Example: %(title)s.%(ext)s

.PARAMETER OutputPath
    The directory files are saved to

    Default value: The current PowerShell location

.PARAMETER ConcurrentFragments
    The number of fragments of a DASH/HLS video to download concurrently

.PARAMETER LimitRate
    The maximum download rate in bytes per second

    Example: 50K or 4.2M

.PARAMETER Retries
    The number of retries

.PARAMETER PlaylistItems
    The playlist items to download

    Example: 1:3,7,-5::2

.PARAMETER NoOverwrites
    Do not overwrite files that already exist

.PARAMETER ForceOverwrites
    Overwrite all video & metadata files

.PARAMETER NoPlaylist
    Download only the video if the URL refers to a video & a playlist

.PARAMETER EmbedMetadata
    Embed metadata & chapters in the file

.PARAMETER EmbedThumbnail
    Embed the thumbnail in the file as cover art

.PARAMETER EmbedChapters
    Add chapter markers to the file

.PARAMETER EmbedSubtitles
    Embed subtitles in the file

.PARAMETER WriteSubtitles
    Write subtitle files

.PARAMETER WriteAutoSubtitles
    Write automatically generated subtitle files

.PARAMETER SubtitleLanguages
    The subtitle languages to download

    Example: en.*,ja

.PARAMETER WriteThumbnail
    Write the thumbnail image to disk

.PARAMETER ConvertThumbnails
    Convert the thumbnails to another format

    Example: jpg

.PARAMETER CookiesFromBrowser
    The browser to load cookies from

    Example: firefox or chrome:Profile 1

.PARAMETER CookiesFile
    A Netscape formatted cookies file

.PARAMETER DownloadArchive
    A file used to record & skip videos that have already been downloaded

.PARAMETER Proxy
    A HTTP, HTTPS, or SOCKS proxy URL

.PARAMETER FfmpegLocation
    The location of the ffmpeg binary or its directory

.PARAMETER RestrictFilenames
    Restrict filenames to only ASCII characters

.PARAMETER WindowsFilenames
    Force filenames to be Windows compatible

.PARAMETER IgnoreErrors
    Ignore download & post-processing errors

.PARAMETER Simulate
    Do not download or write anything to disk

.PARAMETER Quiet
    Hide yt-dlp progress & informational output

.PARAMETER NoProgress
    Do not show the yt-dlp progress bar

.PARAMETER AdditionalArguments
    Any additional raw yt-dlp command line arguments

    Example: '--sponsorblock-remove', 'sponsor'

.PARAMETER PassThru
    Returns a file object for every file that was saved

.EXAMPLE
    Invoke-YTdlp -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -Format 'bestvideo*+bestaudio/best' -MergeOutputFormat mkv

    Downloads the best quality video & audio and merges them into a mkv file in the current directory

.EXAMPLE
    Invoke-YTdlp -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -ExtractAudio -AudioFormat mp3 -ConcurrentFragments 12 -NoOverwrites -EmbedMetadata -OutputTemplate '%(title)s.%(ext)s' -Verbose

    Matches the yt-dlp command [ yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s" ]

.EXAMPLE
    Invoke-YTdlp -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -Simulate -AdditionalArguments '--print', 'title'

    Prints the title of the video without downloading it

.EXAMPLE
    Invoke-YTdlp -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -Format 'bestaudio' -WhatIf

    Shows the yt-dlp command line that would be run without running it

.INPUTS
    System.String

.OUTPUTS
    System.IO.FileInfo

.LINK
    https://github.com/yt-dlp/yt-dlp#usage-and-options

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [OutputType([System.IO.FileInfo])]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [Alias('Uri')]
        [string[]]$Url,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ExecutablePath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Format,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$FormatSort,

        [Parameter(Mandatory = $false)]
        [ValidateSet('avi', 'flv', 'mkv', 'mov', 'mp4', 'webm')]
        [string]$MergeOutputFormat,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$RemuxVideo,

        [Parameter(Mandatory = $false)]
        [switch]$ExtractAudio,

        [Parameter(Mandatory = $false)]
        [ValidateSet('best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav')]
        [string]$AudioFormat,

        [Parameter(Mandatory = $false)]
        [ValidatePattern('^(10|[0-9])$|^\d+[kK]$')]
        [string]$AudioQuality,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputTemplate,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 64)]
        [int]$ConcurrentFragments,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$LimitRate,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 1000)]
        [int]$Retries,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$PlaylistItems,

        [Parameter(Mandatory = $false)]
        [switch]$NoOverwrites,

        [Parameter(Mandatory = $false)]
        [switch]$ForceOverwrites,

        [Parameter(Mandatory = $false)]
        [switch]$NoPlaylist,

        [Parameter(Mandatory = $false)]
        [switch]$EmbedMetadata,

        [Parameter(Mandatory = $false)]
        [switch]$EmbedThumbnail,

        [Parameter(Mandatory = $false)]
        [switch]$EmbedChapters,

        [Parameter(Mandatory = $false)]
        [switch]$EmbedSubtitles,

        [Parameter(Mandatory = $false)]
        [switch]$WriteSubtitles,

        [Parameter(Mandatory = $false)]
        [switch]$WriteAutoSubtitles,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string[]]$SubtitleLanguages,

        [Parameter(Mandatory = $false)]
        [switch]$WriteThumbnail,

        [Parameter(Mandatory = $false)]
        [ValidateSet('jpg', 'png', 'webp')]
        [string]$ConvertThumbnails,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$CookiesFromBrowser,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$CookiesFile,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$DownloadArchive,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Proxy,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$FfmpegLocation,

        [Parameter(Mandatory = $false)]
        [switch]$RestrictFilenames,

        [Parameter(Mandatory = $false)]
        [switch]$WindowsFilenames,

        [Parameter(Mandatory = $false)]
        [switch]$IgnoreErrors,

        [Parameter(Mandatory = $false)]
        [switch]$Simulate,

        [Parameter(Mandatory = $false)]
        [switch]$Quiet,

        [Parameter(Mandatory = $false)]
        [switch]$NoProgress,

        [Parameter(Mandatory = $false)]
        [string[]]$AdditionalArguments,

        [Parameter(Mandatory = $false)]
        [switch]$PassThru
    )

    begin {

        $ExecutableParameter = @{ ErrorIfMissing = $true }
        if ($ExecutablePath) { $ExecutableParameter['Path'] = $ExecutablePath }

        $Executable = Get-YTdlpExecutable @ExecutableParameter

        #yt-dlp runs in the process working directory which is not the PowerShell location
        $ResolvePath = { param ($Path) $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path) }

        #Show yt-dlp progress by default, -InformationAction SilentlyContinue or -Quiet hides it
        if (-not $PSBoundParameters.ContainsKey('InformationAction')) {
            $InformationPreference = 'Continue'
        }

    }

    process {

        $Bound = @{}
        foreach ($Key in $PSBoundParameters.Keys) { $Bound[$Key] = $PSBoundParameters[$Key] }

        if (-not $Bound.ContainsKey('OutputPath')) {
            $Bound['OutputPath'] = (Get-Location).ProviderPath
        }

        foreach ($Key in 'OutputPath', 'CookiesFile', 'DownloadArchive') {
            if ($Bound.ContainsKey($Key)) { $Bound[$Key] = & $ResolvePath $Bound[$Key] }
        }

        $Arguments = [System.Collections.Generic.List[string]]::new()
        $Arguments.AddRange([string[]]@(ConvertTo-YTdlpArgumentList -BoundParameter $Bound))

        #Progress as individual lines instead of a carriage return rewritten line
        $Arguments.Add('--newline')

        if ($VerbosePreference -eq 'Continue') {
            $Arguments.Add('--verbose')
        }

        $TempFile = $null
        if ($PassThru -and -not $Simulate) {
            $TempFile = [System.IO.Path]::GetTempFileName()
            $Arguments.Add('--print-to-file')
            $Arguments.Add('after_move:filepath')
            $Arguments.Add($TempFile)
        }

        if ($AdditionalArguments) {
            $Arguments.AddRange([string[]]$AdditionalArguments)
        }

        $Arguments.Add('--')
        $Arguments.AddRange([string[]]$Url)

        try {

            if ($PSCmdlet.ShouldProcess(($Url -join ', '), "yt-dlp $(ConvertTo-YTdlpArgumentString -Argument $Arguments.ToArray())")) {

                Invoke-YTdlpProcess -FilePath $Executable -ArgumentList $Arguments.ToArray()

                if ($TempFile -and (Test-Path -Path $TempFile -PathType Leaf)) {

                    Get-Content -Path $TempFile -Encoding UTF8 |
                        Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } |
                            ForEach-Object { Get-Item -LiteralPath $_ }

                }

            }

        }
        finally {

            if ($TempFile -and (Test-Path -Path $TempFile)) {
                Remove-Item -Path $TempFile -Force -ErrorAction SilentlyContinue -WhatIf:$false
            }

        }

    }

}
