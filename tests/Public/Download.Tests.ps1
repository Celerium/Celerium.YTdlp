<#
.SYNOPSIS
    Pester tests for Invoke-YTdlp, Save-YTdlpVideo, Save-YTdlpAudio, & Get-YTdlpVideoInfo

.DESCRIPTION
    Pester tests for the public functions which download videos & audio.

    yt-dlp is never run, the process runner is mocked & the command line that
    would have been run is verified.

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Public\Download.Tests.ps1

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

    $ExampleUrl = 'https://www.youtube.com/watch?v=cE0wfjsybIQ'

    #Mock bodies run in the test script scope so the arguments are stored there & read back by the tests
    function Get-LastArgument {
        $script:LastArgument
    }

    function Get-ArgumentValue {
        param ([string[]]$Argument, [string]$Name)
        $Index = [array]::IndexOf($Argument, $Name)
        if ($Index -ge 0) { $Argument[$Index + 1] }
    }

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "[ $BuildTarget ] Invoke-YTdlp" {

    BeforeEach {

        Mock Get-YTdlpExecutable { 'C:\fake\yt-dlp.exe' } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess {
            $script:LastArgument = $ArgumentList
            $Index = [array]::IndexOf($ArgumentList, '--print-to-file')
            if ($Index -ge 0 -and $env:YTDLP_TEST_FILE) {
                Set-Content -Path $ArgumentList[$Index + 2] -Value $env:YTDLP_TEST_FILE
            }
        } -ModuleName $ModuleName

        $script:LastArgument = $null

    }

    It "Builds the command line for the example audio download" {

        $Parameters = @{
            Url                 = $ExampleUrl
            ExtractAudio        = $true
            AudioFormat         = 'mp3'
            ConcurrentFragments = 12
            NoOverwrites        = $true
            EmbedMetadata       = $true
            OutputTemplate      = '%(title)s.%(ext)s'
        }
        Invoke-YTdlp @Parameters

        $Argument = Get-LastArgument
        $Argument | Should -Contain '--extract-audio'
        $Argument | Should -Contain '--no-overwrites'
        $Argument | Should -Contain '--embed-metadata'
        Get-ArgumentValue -Argument $Argument -Name '--audio-format' | Should -Be 'mp3'
        Get-ArgumentValue -Argument $Argument -Name '--concurrent-fragments' | Should -Be '12'
        Get-ArgumentValue -Argument $Argument -Name '--output' | Should -Be '%(title)s.%(ext)s'

    }

    It "Uses the executable path found by Get-YTdlpExecutable" {
        Invoke-YTdlp -Url $ExampleUrl
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $FilePath -eq 'C:\fake\yt-dlp.exe' }
    }

    It "Passes URLs after the -- separator so they can not be treated as options" {
        Invoke-YTdlp -Url '--exec calc', $ExampleUrl -AdditionalArguments '--no-warnings'
        $Argument = Get-LastArgument
        $Separator = [array]::IndexOf($Argument, '--')
        $Separator | Should -BeGreaterThan 0
        $Argument[$Separator + 1] | Should -Be '--exec calc'
        $Argument[$Separator + 2] | Should -Be $ExampleUrl
        [array]::IndexOf($Argument, '--no-warnings') | Should -BeLessThan $Separator
    }

    It "Shows progress as individual lines" {
        Invoke-YTdlp -Url $ExampleUrl
        Get-LastArgument | Should -Contain '--newline'
    }

    It "Only adds --verbose when -Verbose is used" {
        Invoke-YTdlp -Url $ExampleUrl
        Get-LastArgument | Should -Not -Contain '--verbose'
        Invoke-YTdlp -Url $ExampleUrl -Verbose 4>$null
        Get-LastArgument | Should -Contain '--verbose'
    }

    It "Saves to the current PowerShell location by default" {
        Invoke-YTdlp -Url $ExampleUrl
        Get-ArgumentValue -Argument (Get-LastArgument) -Name '--paths' | Should -Be (Get-Location).ProviderPath
    }

    It "Resolves a relative -OutputPath against the PowerShell location" {
        Push-Location -Path $TestDrive
        try {
            Invoke-YTdlp -Url $ExampleUrl -OutputPath 'Videos'
            Get-ArgumentValue -Argument (Get-LastArgument) -Name '--paths' | Should -Be (Join-Path -Path (Get-Location).ProviderPath -ChildPath 'Videos')
        }
        finally {
            Pop-Location
        }
    }

    It "Runs yt-dlp once for an array of URLs" {
        Invoke-YTdlp -Url $ExampleUrl, 'https://example.com/other'
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 1 -Exactly
    }

    It "Runs yt-dlp for every URL received from the pipeline" {
        $ExampleUrl, 'https://example.com/other' | Invoke-YTdlp
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 2 -Exactly
    }

    It "Does not run yt-dlp with -WhatIf" {
        Invoke-YTdlp -Url $ExampleUrl -WhatIf
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 0 -Exactly
    }

    It "Returns the saved files with -PassThru" {
        $MediaFile = Join-Path -Path $TestDrive -ChildPath 'video.mkv'
        Set-Content -Path $MediaFile -Value 'data'
        $env:YTDLP_TEST_FILE = $MediaFile
        try {
            $Result = Invoke-YTdlp -Url $ExampleUrl -PassThru
        }
        finally {
            Remove-Item -Path Env:\YTDLP_TEST_FILE -ErrorAction SilentlyContinue
        }

        $Result | Should -BeOfType [System.IO.FileInfo]
        $Result.FullName | Should -Be $MediaFile

        $Argument = Get-LastArgument
        $Separator = [array]::IndexOf($Argument, '--')
        Test-Path -Path $Argument[$Separator - 1] | Should -BeFalse -Because 'the temporary file should be removed'
    }

    It "Does not request a file list with -PassThru & -Simulate" {
        Invoke-YTdlp -Url $ExampleUrl -PassThru -Simulate
        Get-LastArgument | Should -Not -Contain '--print-to-file'
    }

    It "Throws when yt-dlp is not installed" {
        Mock Get-YTdlpExecutable { throw 'yt-dlp was not found' } -ModuleName $ModuleName
        { Invoke-YTdlp -Url $ExampleUrl } | Should -Throw '*yt-dlp was not found*'
    }

    It "Validates parameter values" {
        { Invoke-YTdlp -Url $ExampleUrl -AudioQuality 'loud' } | Should -Throw
        { Invoke-YTdlp -Url $ExampleUrl -ConcurrentFragments 0 } | Should -Throw
        { Invoke-YTdlp -Url $ExampleUrl -MergeOutputFormat 'exe' } | Should -Throw
        { Invoke-YTdlp -Url '' } | Should -Throw
    }

    It "Accepts bitrate & numeric audio qualities" {
        { Invoke-YTdlp -Url $ExampleUrl -AudioQuality '320K' } | Should -Not -Throw
        { Invoke-YTdlp -Url $ExampleUrl -AudioQuality '0' } | Should -Not -Throw
    }

}

Describe "[ $BuildTarget ] Save-YTdlpVideo" {

    BeforeEach {
        Mock Get-YTdlpExecutable { 'C:\fake\yt-dlp.exe' } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess { $script:LastArgument = $ArgumentList } -ModuleName $ModuleName
    }

    It "Uses the highest quality settings by default" {

        Save-YTdlpVideo -Url $ExampleUrl | Out-Null

        $Argument = Get-LastArgument
        Get-ArgumentValue -Argument $Argument -Name '--format' | Should -Be 'bestvideo*+bestaudio/best'
        Get-ArgumentValue -Argument $Argument -Name '--format-sort' | Should -Be 'res,fps,hdr,vcodec,acodec,br'
        Get-ArgumentValue -Argument $Argument -Name '--merge-output-format' | Should -Be 'mkv'
        Get-ArgumentValue -Argument $Argument -Name '--concurrent-fragments' | Should -Be '12'
        Get-ArgumentValue -Argument $Argument -Name '--output' | Should -Be '%(title)s.%(ext)s'
        Get-ArgumentValue -Argument $Argument -Name '--convert-thumbnails' | Should -Be 'jpg'
        $Argument | Should -Contain '--embed-metadata'
        $Argument | Should -Contain '--embed-chapters'
        $Argument | Should -Contain '--embed-thumbnail'
        $Argument | Should -Not -Contain '--extract-audio'
        $Argument | Should -Not -Contain '--no-overwrites'

    }

    It "Allows the defaults to be changed" {

        Save-YTdlpVideo -Url $ExampleUrl -MergeOutputFormat mp4 -ConcurrentFragments 4 -NoOverwrites -NoPlaylist -EmbedSubtitles -SubtitleLanguages 'en.*' -FfmpegLocation 'C:\ffmpeg' | Out-Null

        $Argument = Get-LastArgument
        Get-ArgumentValue -Argument $Argument -Name '--merge-output-format' | Should -Be 'mp4'
        Get-ArgumentValue -Argument $Argument -Name '--concurrent-fragments' | Should -Be '4'
        Get-ArgumentValue -Argument $Argument -Name '--sub-langs' | Should -Be 'en.*'
        Get-ArgumentValue -Argument $Argument -Name '--ffmpeg-location' | Should -Be 'C:\ffmpeg'
        $Argument | Should -Contain '--no-overwrites'
        $Argument | Should -Contain '--no-playlist'
        $Argument | Should -Contain '--embed-subs'

    }

    It "Does not run yt-dlp with -WhatIf" {
        Save-YTdlpVideo -Url $ExampleUrl -WhatIf
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 0 -Exactly
    }

}

Describe "[ $BuildTarget ] Save-YTdlpAudio" {

    BeforeEach {
        Mock Get-YTdlpExecutable { 'C:\fake\yt-dlp.exe' } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess { $script:LastArgument = $ArgumentList } -ModuleName $ModuleName
    }

    It "Converts to the highest quality mp3 by default" {

        Save-YTdlpAudio -Url $ExampleUrl | Out-Null

        $Argument = Get-LastArgument
        Get-ArgumentValue -Argument $Argument -Name '--format' | Should -Be 'bestaudio/best'
        Get-ArgumentValue -Argument $Argument -Name '--audio-format' | Should -Be 'mp3'
        Get-ArgumentValue -Argument $Argument -Name '--audio-quality' | Should -Be '0'
        Get-ArgumentValue -Argument $Argument -Name '--concurrent-fragments' | Should -Be '12'
        Get-ArgumentValue -Argument $Argument -Name '--output' | Should -Be '%(title)s.%(ext)s'
        $Argument | Should -Contain '--extract-audio'
        $Argument | Should -Contain '--embed-metadata'
        $Argument | Should -Contain '--embed-thumbnail'

    }

    It "Matches the example yt-dlp command" {
        #yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s"
        Save-YTdlpAudio -Url $ExampleUrl -NoOverwrites -Verbose 4>$null | Out-Null

        $Argument = Get-LastArgument
        $Argument | Should -Contain '--extract-audio'
        $Argument | Should -Contain '--no-overwrites'
        $Argument | Should -Contain '--verbose'
        $Argument | Should -Contain '--embed-metadata'
        Get-ArgumentValue -Argument $Argument -Name '--audio-format' | Should -Be 'mp3'
        Get-ArgumentValue -Argument $Argument -Name '--concurrent-fragments' | Should -Be '12'
    }

    It "Allows the audio format & quality to be changed" {
        Save-YTdlpAudio -Url $ExampleUrl -AudioFormat flac -AudioQuality '320K' | Out-Null
        $Argument = Get-LastArgument
        Get-ArgumentValue -Argument $Argument -Name '--audio-format' | Should -Be 'flac'
        Get-ArgumentValue -Argument $Argument -Name '--audio-quality' | Should -Be '320K'
    }

    It "Does not run yt-dlp with -WhatIf" {
        Save-YTdlpAudio -Url $ExampleUrl -WhatIf
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 0 -Exactly
    }

}

Describe "[ $BuildTarget ] Get-YTdlpVideoInfo" {

    BeforeEach {
        Mock Get-YTdlpExecutable { 'C:\fake\yt-dlp.exe' } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess {
            $script:LastArgument = $ArgumentList
            '{"id": "cE0wfjsybIQ",', '"title": "Test video", "duration": 192}'
        } -ModuleName $ModuleName
    }

    It "Returns the metadata as an object" {
        $Result = Get-YTdlpVideoInfo -Url $ExampleUrl
        $Result.id | Should -Be 'cE0wfjsybIQ'
        $Result.title | Should -Be 'Test video'
        $Result.duration | Should -Be 192
    }

    It "Requests the json & captures the output" {
        Get-YTdlpVideoInfo -Url $ExampleUrl -NoPlaylist | Out-Null

        $Argument = Get-LastArgument
        $Argument | Should -Contain '--dump-single-json'
        $Argument | Should -Contain '--no-playlist'
        $Argument[-2] | Should -Be '--'
        $Argument[-1] | Should -Be $ExampleUrl
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $CaptureOutput }
    }

    It "Runs yt-dlp once for every URL" {
        $ExampleUrl, 'https://example.com/other' | Get-YTdlpVideoInfo | Out-Null
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 2 -Exactly
    }

}
