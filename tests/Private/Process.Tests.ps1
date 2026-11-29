<#
.SYNOPSIS
    Pester tests for Get-YTdlpExecutable & Invoke-YTdlpProcess

.DESCRIPTION
    Pester tests for the private functions which find & run yt-dlp.

    Invoke-YTdlpProcess is tested against the PowerShell host running the tests so
    the same tests work on Windows, Linux, & macOS.

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Private\Process.Tests.ps1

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

    #The running PowerShell host is a real cross platform executable to test the process wrapper with
    $HostPath = (Get-Process -Id $PID).Path

    function Get-HostArgument {
        param ([string]$Script)
        '-NoProfile', '-NonInteractive', '-EncodedCommand', [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($Script))
    }

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

Describe "[ $BuildTarget ] Get-YTdlpExecutable" {

    It "Resolves an explicit path" {
        Get-YTdlpExecutable -Path $HostPath | Should -Be (Resolve-Path -Path $HostPath).ProviderPath
    }

    It "Throws when an explicit path does not exist" {
        { Get-YTdlpExecutable -Path (Join-Path -Path $TestDrive -ChildPath 'missing-yt-dlp') } | Should -Throw '*was not found*'
    }

    It "Finds yt-dlp on the PATH" {
        Mock Get-Command { [pscustomobject]@{ Source = 'C:\fake\yt-dlp' } } -ModuleName $ModuleName
        Get-YTdlpExecutable | Should -Be 'C:\fake\yt-dlp'
    }

    Context "yt-dlp is not installed" {

        BeforeEach {
            Mock Get-Command { $null } -ModuleName $ModuleName
            Mock Test-Path { $false } -ModuleName $ModuleName
        }

        It "Returns nothing" {
            Get-YTdlpExecutable | Should -BeNullOrEmpty
        }

        It "Throws when -ErrorIfMissing is used" {
            { Get-YTdlpExecutable -ErrorIfMissing } | Should -Throw '*Install-YTdlp*'
        }

    }

}

Describe "[ $BuildTarget ] Invoke-YTdlpProcess" {

    It "Returns standard output when -CaptureOutput is used" {
        $Result = Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script "'one'; 'two'") -CaptureOutput
        $Result | Should -Be @('one', 'two')
    }

    It "Writes standard output to the information stream by default" {
        Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script "'hello'") -InformationVariable Info -InformationAction SilentlyContinue
        $Info.MessageData | Should -Contain 'hello'
    }

    It "Reads output as UTF-8" {
        $Script = "[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new(`$false); [Console]::Out.WriteLine([string][char]0x00E9 + [char]0x2713)"
        $Result = Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script $Script) -CaptureOutput
        $Result | Should -Be ([string][char]0x00E9 + [char]0x2713)
    }

    It "Passes arguments with spaces & quotes unchanged" {
        $ScriptFile = Join-Path -Path $TestDrive -ChildPath 'Echo.ps1'
        Set-Content -Path $ScriptFile -Value 'param($Value) $Value'
        $Value = 'a "quoted" value\'
        $Result = Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList '-NoProfile', '-NonInteractive', '-File', $ScriptFile, '-Value', $Value -CaptureOutput
        $Result | Should -Be $Value
    }

    It "Throws with the ERROR message when the exit code is not zero" {
        $Script = "[Console]::Error.WriteLine('ERROR: something broke'); exit 3"
        { Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script $Script) } | Should -Throw '*exited with code `[ 3 `]*something broke*'
    }

    It "Does not throw for ignored exit codes" {
        { Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script 'exit 3') -IgnoreExitCode 3 } | Should -Not -Throw
    }

    It "Converts WARNING lines to warnings" {
        $Script = "[Console]::Error.WriteLine('WARNING: careful')"
        Invoke-YTdlpProcess -FilePath $HostPath -ArgumentList (Get-HostArgument -Script $Script) -WarningVariable Warnings -WarningAction SilentlyContinue
        $Warnings.Message | Should -Contain 'careful'
    }

    It "Throws when the executable does not exist" {
        { Invoke-YTdlpProcess -FilePath (Join-Path -Path $TestDrive -ChildPath 'missing-executable') } | Should -Throw
    }

}
