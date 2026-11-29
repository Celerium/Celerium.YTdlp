<#
.SYNOPSIS
    Pester tests for Get-YTdlpVersion, Install-YTdlp, & Update-YTdlp

.DESCRIPTION
    Pester tests for the public functions which check, install, & update yt-dlp.

    Everything that talks to winget, GitHub, or yt-dlp is mocked except for the
    tests tagged with [ Integration ] which need yt-dlp to be installed
    & [ Online ] which need internet access.

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Public\Versioning.Tests.ps1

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
    $HasYTdlp = [bool](Get-Command -Name 'yt-dlp' -CommandType Application -ErrorAction SilentlyContinue)
}

BeforeAll {

    $RootPath = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
    $IsWindowsHost = $IsWindows -or $PSEdition -eq 'Desktop'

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

Describe "[ $BuildTarget ] Get-YTdlpVersion" {

    BeforeEach {
        Mock Get-YTdlpExecutable { 'C:\fake\yt-dlp' } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess { '2026.01.01' } -ModuleName $ModuleName
        Mock Get-YTdlpLatestRelease { [pscustomobject]@{ Version = '2026.10.26'; Url = 'https://example.com/release' } } -ModuleName $ModuleName
    }

    It "Reports an available update when the local version is older" {
        $Result = Get-YTdlpVersion
        $Result.InstalledVersion | Should -Be '2026.01.01'
        $Result.LatestVersion | Should -Be '2026.10.26'
        $Result.UpdateAvailable | Should -BeTrue
        $Result.Status | Should -Be 'UpdateAvailable'
        $Result.ReleaseUrl | Should -Be 'https://example.com/release'
    }

    It "Reports up to date when the versions match" {
        Mock Invoke-YTdlpProcess { '2026.10.26' } -ModuleName $ModuleName
        $Result = Get-YTdlpVersion
        $Result.UpdateAvailable | Should -BeFalse
        $Result.Status | Should -Be 'UpToDate'
    }

    It "Reports up to date when the local version is newer than the latest stable (nightly)" {
        Mock Invoke-YTdlpProcess { '2026.11.01.232333' } -ModuleName $ModuleName
        (Get-YTdlpVersion).Status | Should -Be 'UpToDate'
    }

    It "Compares versions numerically & not alphabetically" {
        Mock Invoke-YTdlpProcess { '2026.9.5' } -ModuleName $ModuleName
        Mock Get-YTdlpLatestRelease { [pscustomobject]@{ Version = '2026.10.1'; Url = '' } } -ModuleName $ModuleName
        (Get-YTdlpVersion).Status | Should -Be 'UpdateAvailable'
    }

    It "Reports not installed when yt-dlp is missing" {
        Mock Get-YTdlpExecutable { $null } -ModuleName $ModuleName
        $Result = Get-YTdlpVersion
        $Result.Status | Should -Be 'NotInstalled'
        $Result.InstalledVersion | Should -BeNullOrEmpty
        $Result.UpdateAvailable | Should -BeFalse
    }

    It "Reports unknown with a warning when GitHub can not be reached" {
        Mock Get-YTdlpLatestRelease { throw 'offline' } -ModuleName $ModuleName
        $Result = Get-YTdlpVersion -WarningVariable Warnings -WarningAction SilentlyContinue
        $Result.Status | Should -Be 'Unknown'
        $Result.LatestVersion | Should -BeNullOrEmpty
        $Warnings | Should -Not -BeNullOrEmpty
    }

    It "Does not contact GitHub when -SkipOnlineCheck is used" {
        $Result = Get-YTdlpVersion -SkipOnlineCheck
        $Result.Status | Should -Be 'Unknown'
        Should -Invoke Get-YTdlpLatestRelease -ModuleName $ModuleName -Times 0 -Exactly
    }

    It "Passes -ExecutablePath to the executable lookup" {
        Get-YTdlpVersion -ExecutablePath 'C:\custom\yt-dlp' | Out-Null
        Should -Invoke Get-YTdlpExecutable -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Path -eq 'C:\custom\yt-dlp' }
    }

}

Describe "[ $BuildTarget ] Get-YTdlpVersion with the installed yt-dlp" -Tag 'Integration' -Skip:(-not $HasYTdlp) {

    It "Reads the version of the real installed yt-dlp" {
        (Get-YTdlpVersion -SkipOnlineCheck).InstalledVersion | Should -Match '^\d{4}\.\d{2}\.\d{2}'
    }

}

Describe "[ $BuildTarget ] Install-YTdlp" {

    Context "On a platform without winget" -Skip:$IsWindowsHost {

        It "Throws with install guidance" {
            { Install-YTdlp } | Should -Throw '*only available on Windows*'
        }

    }

    Context "On Windows" -Skip:(-not $IsWindowsHost) {

        BeforeEach {
            Mock Get-YTdlpVersion { [pscustomobject]@{ Path = $null; InstalledVersion = $null; Status = 'NotInstalled' } } -ModuleName $ModuleName
            Mock Invoke-YTdlpWinget { 0 } -ModuleName $ModuleName
        }

        It "Installs the yt-dlp.yt-dlp winget package" {
            Install-YTdlp | Out-Null
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ArgumentList[0] -eq 'install' -and $ArgumentList -contains 'yt-dlp.yt-dlp' -and $ArgumentList -contains '--exact' -and $ArgumentList -notcontains '--force'
            }
        }

        It "Skips the install when yt-dlp is already installed" {
            Mock Get-YTdlpVersion { [pscustomobject]@{ Path = 'C:\fake\yt-dlp.exe'; InstalledVersion = '2026.10.26'; Status = 'Unknown' } } -ModuleName $ModuleName
            (Install-YTdlp).InstalledVersion | Should -Be '2026.10.26'
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Reinstalls with -Force" {
            Mock Get-YTdlpVersion { [pscustomobject]@{ Path = 'C:\fake\yt-dlp.exe'; InstalledVersion = '2026.10.26'; Status = 'Unknown' } } -ModuleName $ModuleName
            Install-YTdlp -Force | Out-Null
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ArgumentList -contains '--force' }
        }

        It "Accepts the winget already installed exit code" {
            Mock Invoke-YTdlpWinget { -1978335135 } -ModuleName $ModuleName
            { Install-YTdlp } | Should -Not -Throw
        }

        It "Throws when winget fails" {
            Mock Invoke-YTdlpWinget { 1 } -ModuleName $ModuleName
            { Install-YTdlp } | Should -Throw '*exit code `[ 1 `]*'
        }

        It "Does not run winget with -WhatIf" {
            Install-YTdlp -WhatIf
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

}

Describe "[ $BuildTarget ] Update-YTdlp" {

    BeforeEach {
        #Mock bodies run in the test script scope
        $script:VersionResults = [System.Collections.Generic.Queue[object]]::new()
        Mock Invoke-YTdlpWinget { 0 } -ModuleName $ModuleName
        Mock Invoke-YTdlpProcess { } -ModuleName $ModuleName
    }

    It "Throws when yt-dlp is not installed" {
        Mock Get-YTdlpVersion { [pscustomobject]@{ Status = 'NotInstalled' } } -ModuleName $ModuleName
        { Update-YTdlp } | Should -Throw '*Install-YTdlp*'
    }

    It "Does nothing when yt-dlp is already the latest stable version" {
        Mock Get-YTdlpVersion { [pscustomobject]@{ Status = 'UpToDate'; InstalledVersion = '2026.10.26'; LatestVersion = '2026.10.26'; UpdateAvailable = $false; Path = 'C:\fake\yt-dlp' } } -ModuleName $ModuleName
        (Update-YTdlp).Status | Should -Be 'UpToDate'
        Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 0 -Exactly
        Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 0 -Exactly
    }

    Context "An update is available" {

        BeforeEach {
            Mock Get-YTdlpVersion {
                $Next = $script:VersionResults.Dequeue()
                $Next
            } -ModuleName $ModuleName

            $script:VersionResults.Enqueue([pscustomobject]@{ Status = 'UpdateAvailable'; InstalledVersion = '2026.01.01'; LatestVersion = '2026.10.26'; UpdateAvailable = $true; Path = 'C:\fake\yt-dlp' })
            $script:VersionResults.Enqueue([pscustomobject]@{ Status = 'UpToDate'; InstalledVersion = '2026.10.26'; LatestVersion = '2026.10.26'; UpdateAvailable = $false; Path = 'C:\fake\yt-dlp' })
        }

        It "Upgrades with winget & returns the new version" {
            $Result = Update-YTdlp -Method Winget
            $Result.InstalledVersion | Should -Be '2026.10.26'
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ArgumentList[0] -eq 'upgrade' -and $ArgumentList -contains 'yt-dlp.yt-dlp'
            }
        }

        It "Accepts the winget no applicable update exit code" {
            Mock Invoke-YTdlpWinget { -1978335189 } -ModuleName $ModuleName
            { Update-YTdlp -Method Winget } | Should -Not -Throw
        }

        It "Throws when winget fails" {
            Mock Invoke-YTdlpWinget { 5 } -ModuleName $ModuleName
            { Update-YTdlp -Method Winget } | Should -Throw '*exit code `[ 5 `]*'
        }

        It "Uses the yt-dlp self updater with -Method SelfUpdate" {
            Update-YTdlp -Method SelfUpdate | Out-Null
            Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $FilePath -eq 'C:\fake\yt-dlp' -and $ArgumentList[0] -eq '--update-to' -and $ArgumentList[1] -eq 'stable'
            }
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Picks the update method for the platform with -Method Auto" {
            Update-YTdlp | Out-Null
            if ($IsWindowsHost) {
                Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 1 -Exactly
            }
            else {
                Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 1 -Exactly
            }
        }

        It "Does not update with -WhatIf" {
            Update-YTdlp -WhatIf
            Should -Invoke Invoke-YTdlpWinget -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Invoke-YTdlpProcess -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Warns when the update source has not published the latest release yet" {
            $script:VersionResults.Clear()
            $script:VersionResults.Enqueue([pscustomobject]@{ Status = 'UpdateAvailable'; InstalledVersion = '2026.01.01'; LatestVersion = '2026.10.26'; UpdateAvailable = $true; Path = 'C:\fake\yt-dlp' })
            $script:VersionResults.Enqueue([pscustomobject]@{ Status = 'UpdateAvailable'; InstalledVersion = '2026.10.01'; LatestVersion = '2026.10.26'; UpdateAvailable = $true; Path = 'C:\fake\yt-dlp' })
            Update-YTdlp -Method Winget -WarningVariable Warnings -WarningAction SilentlyContinue | Out-Null
            $Warnings | Should -Not -BeNullOrEmpty
        }

    }

}
