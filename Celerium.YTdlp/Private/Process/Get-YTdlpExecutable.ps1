function Get-YTdlpExecutable {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Get-YTdlpExecutable
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Finds the yt-dlp executable

.DESCRIPTION
    The Get-YTdlpExecutable function finds the yt-dlp executable. If a path
    is supplied it is validated, otherwise the PATH is searched & on Windows the
    default winget locations are checked as well because a freshly installed winget
    package is not always on the PATH of the current session.

.PARAMETER Path
    Defines an explicit path to the yt-dlp executable

.PARAMETER ErrorIfMissing
    Throws an error instead of returning nothing when the executable is not found

.EXAMPLE
    Get-YTdlpExecutable

    Returns the full path to yt-dlp or nothing if yt-dlp is not installed

.EXAMPLE
    Get-YTdlpExecutable -ErrorIfMissing

    Returns the full path to yt-dlp or throws an error if yt-dlp is not installed

.INPUTS
    N/A

.OUTPUTS
    System.String

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [Parameter(Mandatory = $false)]
        [switch]$ErrorIfMissing
    )

    if ($Path) {

        if (Test-Path -Path $Path -PathType Leaf) {
            return (Resolve-Path -Path $Path).ProviderPath
        }

        throw "The yt-dlp executable was not found at [ $Path ]"

    }

    $Command = Get-Command -Name 'yt-dlp' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($Command) {
        return $Command.Source
    }

    if ($IsWindows -or $PSEdition -eq 'Desktop') {

        $WingetLinks = Join-Path -Path $env:LOCALAPPDATA -ChildPath 'Microsoft\WinGet\Links\yt-dlp.exe'
        if (Test-Path -Path $WingetLinks -PathType Leaf) {
            return $WingetLinks
        }

        $WingetPackages = Join-Path -Path $env:LOCALAPPDATA -ChildPath 'Microsoft\WinGet\Packages'
        if (Test-Path -Path $WingetPackages -PathType Container) {

            $Package = Get-ChildItem -Path $WingetPackages -Filter 'yt-dlp.yt-dlp*' -Directory -ErrorAction SilentlyContinue |
                        ForEach-Object { Get-ChildItem -Path $_.FullName -Filter 'yt-dlp.exe' -File -ErrorAction SilentlyContinue } |
                            Select-Object -First 1

            if ($Package) {
                return $Package.FullName
            }

        }

    }

    if ($ErrorIfMissing) {
        throw 'yt-dlp was not found. Run Install-YTdlp to install it with winget or use the -ExecutablePath parameter'
    }

}
