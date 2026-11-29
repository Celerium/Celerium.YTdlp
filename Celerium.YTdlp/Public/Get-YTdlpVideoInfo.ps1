function Get-YTdlpVideoInfo {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-YTdlpVideoInfo
    Type: Public

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Gets the metadata of a video without downloading it

.DESCRIPTION
    The Get-YTdlpVideoInfo function gets the metadata of a video, such as the title,
    uploader, duration, & available formats, as a PowerShell object without downloading
    the video. It uses the yt-dlp --dump-single-json option.

.PARAMETER Url
    One or more URLs to get metadata for

.PARAMETER NoPlaylist
    Only get the video if the URL refers to a video & a playlist

.PARAMETER CookiesFromBrowser
    The browser to load cookies from

    Example: firefox or chrome:Profile 1

.PARAMETER ExecutablePath
    Defines an explicit path to the yt-dlp executable

.PARAMETER AdditionalArguments
    Any additional raw yt-dlp command line arguments

.EXAMPLE
    Get-YTdlpVideoInfo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'

    Returns the metadata of the video

.EXAMPLE
    (Get-YTdlpVideoInfo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ').formats | Select-Object format_id, resolution, vcodec, acodec

    Lists the formats available for the video

.INPUTS
    System.String

.OUTPUTS
    System.Management.Automation.PSCustomObject

.LINK
    https://github.com/yt-dlp/yt-dlp#output-template

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [Alias('Uri')]
        [string[]]$Url,

        [Parameter(Mandatory = $false)]
        [switch]$NoPlaylist,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$CookiesFromBrowser,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ExecutablePath,

        [Parameter(Mandatory = $false)]
        [string[]]$AdditionalArguments
    )

    begin {

        $ExecutableParameter = @{ ErrorIfMissing = $true }
        if ($ExecutablePath) { $ExecutableParameter['Path'] = $ExecutablePath }

        $Executable = Get-YTdlpExecutable @ExecutableParameter

    }

    process {

        $Arguments = [System.Collections.Generic.List[string]]::new()
        $Arguments.AddRange([string[]]@(ConvertTo-YTdlpArgumentList -BoundParameter $PSBoundParameters))
        $Arguments.Add('--dump-single-json')

        if ($AdditionalArguments) {
            $Arguments.AddRange([string[]]$AdditionalArguments)
        }

        foreach ($Item in $Url) {

            $Json = Invoke-YTdlpProcess -FilePath $Executable -ArgumentList ($Arguments.ToArray() + '--', $Item) -CaptureOutput

            ($Json -join "`n") | ConvertFrom-Json

        }

    }

}
