function Get-YTdlpLatestRelease {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-YTdlpLatestRelease
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Gets the latest stable yt-dlp release from GitHub

.DESCRIPTION
    The Get-YTdlpLatestRelease function queries the GitHub releases API of the
    yt-dlp project for the latest stable release. The GitHub "latest" release
    never includes pre-releases, drafts, or the separate nightly & master builds.

    When the GITHUB_TOKEN environment variable is present it is used to avoid
    the low anonymous API rate limit, which is helpful on shared CI runners.

.PARAMETER Repository
    The GitHub repository to query

    Default value: yt-dlp/yt-dlp

.EXAMPLE
    Get-YTdlpLatestRelease

    Returns the version, release url, publish date, & asset names of the latest stable release

.INPUTS
    N/A

.OUTPUTS
    System.Management.Automation.PSCustomObject

.LINK
    https://github.com/yt-dlp/yt-dlp/releases/latest
#>

    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Repository = 'yt-dlp/yt-dlp'
    )

    #Windows PowerShell 5.1 does not always negotiate TLS 1.2 which GitHub requires
    if ($PSEdition -eq 'Desktop') {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }

    $Headers = @{
        'Accept'     = 'application/vnd.github+json'
        'User-Agent' = 'Celerium.YTdlp'
    }

    if ($env:GITHUB_TOKEN) {
        $Headers['Authorization'] = "Bearer $env:GITHUB_TOKEN"
    }

    $Uri = "https://api.github.com/repos/$Repository/releases/latest"

    try {
        $Release = Invoke-RestMethod -Uri $Uri -Headers $Headers -Method Get -ErrorAction Stop
    }
    catch {
        throw "Unable to retrieve the latest release from [ $Uri ] - $($_.Exception.Message)"
    }

    [pscustomobject]@{
        Version     = [string]$Release.tag_name
        Url         = [string]$Release.html_url
        PublishedAt = $Release.published_at
        Assets      = @($Release.assets.name)
    }

}
