function ConvertTo-YTdlpArgumentList {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: ConvertTo-YTdlpArgumentList
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Converts Invoke-YTdlp parameters into yt-dlp command line arguments

.DESCRIPTION
    The ConvertTo-YTdlpArgumentList function translates the PowerShell parameters
    used by Invoke-YTdlp into the matching yt-dlp command line options.

    - Value parameters become [ --option value ]
    - Switch parameters become [ --option ] only when they are set to true
    - Array values are joined with a comma

.PARAMETER BoundParameter
    The bound parameters ($PSBoundParameters) to convert

.EXAMPLE
    ConvertTo-YTdlpArgumentList -BoundParameter @{ ExtractAudio = [switch]$true; AudioFormat = 'mp3' }

    Returns: --extract-audio --audio-format mp3

.INPUTS
    N/A

.OUTPUTS
    System.String[]

.LINK
    https://github.com/yt-dlp/yt-dlp#usage-and-options
#>

    [CmdletBinding()]
    [OutputType([string[]])]
    param (
        [Parameter(Mandatory = $true)]
        [System.Collections.IDictionary]$BoundParameter
    )

    $ValueOptions = [ordered]@{
        Format              = '--format'
        FormatSort          = '--format-sort'
        MergeOutputFormat   = '--merge-output-format'
        RemuxVideo          = '--remux-video'
        AudioFormat         = '--audio-format'
        AudioQuality        = '--audio-quality'
        OutputTemplate      = '--output'
        OutputPath          = '--paths'
        ConcurrentFragments = '--concurrent-fragments'
        LimitRate           = '--limit-rate'
        Retries             = '--retries'
        PlaylistItems       = '--playlist-items'
        SubtitleLanguages   = '--sub-langs'
        ConvertThumbnails   = '--convert-thumbnails'
        CookiesFromBrowser  = '--cookies-from-browser'
        CookiesFile         = '--cookies'
        DownloadArchive     = '--download-archive'
        Proxy               = '--proxy'
        FfmpegLocation      = '--ffmpeg-location'
    }

    $SwitchOptions = [ordered]@{
        ExtractAudio        = '--extract-audio'
        NoOverwrites        = '--no-overwrites'
        ForceOverwrites     = '--force-overwrites'
        NoPlaylist          = '--no-playlist'
        EmbedMetadata       = '--embed-metadata'
        EmbedThumbnail      = '--embed-thumbnail'
        EmbedChapters       = '--embed-chapters'
        EmbedSubtitles      = '--embed-subs'
        WriteSubtitles      = '--write-subs'
        WriteAutoSubtitles  = '--write-auto-subs'
        WriteThumbnail      = '--write-thumbnail'
        RestrictFilenames   = '--restrict-filenames'
        WindowsFilenames    = '--windows-filenames'
        IgnoreErrors        = '--ignore-errors'
        Simulate            = '--simulate'
        Quiet               = '--quiet'
        NoProgress          = '--no-progress'
    }

    $Arguments = [System.Collections.Generic.List[string]]::new()

    foreach ($Name in $ValueOptions.Keys) {

        if ($BoundParameter.Keys -contains $Name -and $null -ne $BoundParameter[$Name]) {
            $Arguments.Add($ValueOptions[$Name])
            $Arguments.Add(( @($BoundParameter[$Name]) -join ',' ))
        }

    }

    foreach ($Name in $SwitchOptions.Keys) {

        if ($BoundParameter.Keys -contains $Name -and [bool]$BoundParameter[$Name]) {
            $Arguments.Add($SwitchOptions[$Name])
        }

    }

    @($Arguments.ToArray())

}
