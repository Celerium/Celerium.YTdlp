<#
.SYNOPSIS
    Pester tests for ConvertTo-YTdlpArgumentString & ConvertTo-YTdlpArgumentList

.DESCRIPTION
    Pester tests for the private functions which build the yt-dlp command line

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Private\ConvertTo-YTdlpArgument.Tests.ps1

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

Describe "[ $BuildTarget ] ConvertTo-YTdlpArgumentString" {

    It "Leaves simple arguments untouched" {
        ConvertTo-YTdlpArgumentString -Argument '--format', 'best' | Should -Be '--format best'
    }

    It "Quotes arguments with spaces" {
        ConvertTo-YTdlpArgumentString -Argument '--output', '%(title)s - %(id)s.%(ext)s' | Should -Be '--output "%(title)s - %(id)s.%(ext)s"'
    }

    It "Quotes empty arguments" {
        ConvertTo-YTdlpArgumentString -Argument 'a', '' | Should -Be 'a ""'
    }

    It "Escapes embedded double quotes" {
        ConvertTo-YTdlpArgumentString -Argument 'say "hi"' | Should -Be '"say \"hi\""'
    }

    It "Doubles trailing backslashes of quoted arguments" {
        ConvertTo-YTdlpArgumentString -Argument 'C:\My Videos\' | Should -Be '"C:\My Videos\\"'
    }

    It "Accepts pipeline input" {
        'a b', 'c' | ConvertTo-YTdlpArgumentString | Should -Be '"a b" c'
    }

}

Describe "[ $BuildTarget ] ConvertTo-YTdlpArgumentList" {

    It "Returns nothing for no parameters" {
        @(ConvertTo-YTdlpArgumentList -BoundParameter @{}).Count | Should -Be 0
    }

    It "Converts value parameters" {
        $Result = ConvertTo-YTdlpArgumentList -BoundParameter @{ AudioFormat = 'mp3'; ConcurrentFragments = 12 }
        $Result | Should -Contain '--audio-format'
        $Result[$Result.IndexOf('--audio-format') + 1] | Should -Be 'mp3'
        $Result[$Result.IndexOf('--concurrent-fragments') + 1] | Should -Be '12'
    }

    It "Converts switch parameters only when true" {
        $Result = ConvertTo-YTdlpArgumentList -BoundParameter @{ ExtractAudio = [switch]$true; NoOverwrites = [switch]$false }
        $Result | Should -Contain '--extract-audio'
        $Result | Should -Not -Contain '--no-overwrites'
    }

    It "Joins array values with a comma" {
        $Result = ConvertTo-YTdlpArgumentList -BoundParameter @{ SubtitleLanguages = 'en.*', 'ja' }
        $Result[$Result.IndexOf('--sub-langs') + 1] | Should -Be 'en.*,ja'
    }

    It "Ignores parameters that are not yt-dlp options" {
        @(ConvertTo-YTdlpArgumentList -BoundParameter @{ Url = 'https://example.com'; PassThru = [switch]$true; ExecutablePath = 'x' }).Count | Should -Be 0
    }

    It "Converts a real PSBoundParameters dictionary" {
        function Test-Bound { [CmdletBinding()] param ([string]$Format, [switch]$Quiet) ConvertTo-YTdlpArgumentList -BoundParameter $PSBoundParameters }
        $Result = Test-Bound -Format 'bestaudio' -Quiet
        $Result | Should -Be @('--format', 'bestaudio', '--quiet')
    }

}
