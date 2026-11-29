<#
.SYNOPSIS
    Pester tests for Get-YTdlpLatestRelease & Invoke-YTdlpWinget

.DESCRIPTION
    Pester tests for the private functions which talk to GitHub & winget.

    Tests that need internet access are tagged with [ Online ].

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Private\Release.Tests.ps1

    Runs a pester test and outputs simple results

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.2.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.YTdlp',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$Version = '1.0.0',

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $IsWindowsHost = $IsWindows -or $PSEdition -eq 'Desktop'
}

BeforeAll {

    $RootPath = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent

    switch ($BuildTarget) {
        'built'     { $ModulePath = [System.IO.Path]::Combine($RootPath, 'build', $ModuleName, $Version) }
        'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName }
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
    Import-Module -Name (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1") -ErrorAction Stop

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "[ $BuildTarget ] Get-YTdlpLatestRelease" {

    BeforeEach {
        Mock Invoke-RestMethod {
            [pscustomobject]@{
                tag_name     = '2026.10.26'
                html_url     = 'https://github.com/yt-dlp/yt-dlp/releases/tag/2026.10.26'
                published_at = '2026-10-26T00:00:00Z'
                assets       = @([pscustomobject]@{ name = 'yt-dlp.exe' }, [pscustomobject]@{ name = 'yt-dlp' })
            }
        } -ModuleName $ModuleName
    }

    It "Returns the version, url, & assets of the latest release" {
        $Result = Get-YTdlpLatestRelease
        $Result.Version | Should -Be '2026.10.26'
        $Result.Url | Should -Be 'https://github.com/yt-dlp/yt-dlp/releases/tag/2026.10.26'
        $Result.Assets | Should -Contain 'yt-dlp.exe'
    }

    It "Queries the latest release api of the yt-dlp repository" {
        Get-YTdlpLatestRelease | Out-Null
        Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest' }
    }

    It "Uses GITHUB_TOKEN when it is set" {
        $OriginalToken = $env:GITHUB_TOKEN
        try {
            $env:GITHUB_TOKEN = 'token-value'
            Get-YTdlpLatestRelease | Out-Null
            Should -Invoke Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Headers['Authorization'] -eq 'Bearer token-value' }
        }
        finally {
            $env:GITHUB_TOKEN = $OriginalToken
        }
    }

    It "Throws a helpful error when the request fails" {
        Mock Invoke-RestMethod { throw 'offline' } -ModuleName $ModuleName
        { Get-YTdlpLatestRelease } | Should -Throw '*Unable to retrieve the latest release*offline*'
    }

}

Describe "[ $BuildTarget ] Get-YTdlpLatestRelease against GitHub" -Tag 'Online' {

    It "Gets the real latest stable release" {
        $Result = Get-YTdlpLatestRelease
        $Result.Version | Should -Match '^\d{4}\.\d{2}\.\d{2}'
        $Result.Assets | Should -Contain 'SHA2-256SUMS'
    }

}

Describe "[ $BuildTarget ] Invoke-YTdlpWinget" {

    It "Throws when winget is not available on the platform" -Skip:$IsWindowsHost {
        { Invoke-YTdlpWinget -ArgumentList 'list' } | Should -Throw '*only available on Windows*'
    }

    It "Throws when winget is not installed" -Skip:(-not $IsWindowsHost) {
        Mock Get-Command { $null } -ModuleName $ModuleName
        { Invoke-YTdlpWinget -ArgumentList 'list' } | Should -Throw '*winget was not found*'
    }

}
