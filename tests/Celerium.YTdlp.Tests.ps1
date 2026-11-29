<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Celerium.YTdlp.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:
    Huge thank you to LazyWinAdmin, Vexx32, & JeffBrown for their blog posts!

.SYNOPSIS
    Pester tests for the Celerium.YTdlp module manifest file

.DESCRIPTION
    Pester tests for the Celerium.YTdlp module manifest file

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Celerium.YTdlp.Tests.ps1

    Runs a pester test and outputs simple results

.EXAMPLE
    Invoke-Pester -Path .\tests\Celerium.YTdlp.Tests.ps1 -Output Detailed

    Runs a pester test and outputs detailed results

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

.LINK
    https://vexx32.github.io/2020/07/08/Verify-Module-Help-Pester/
    https://lazywinadmin.com/2016/05/using-pester-to-test-your-comment-based.html
    https://jeffbrown.tech/getting-started-with-pester-testing-in-powershell/
    https://github.com/Celerium/Celerium.YTdlp

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.2.0' }

#Region     [ Parameters ]

#Available in Discovery & Run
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

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

#Available in Describe and Context but NOT It
#Can be used in [ It ] with [ -TestCases @{ VariableName = $VariableName } ]
    BeforeDiscovery {

        $PesterTestName = (Get-Item -Path $PSCommandPath).Name

    }

#Available inside It but NOT Describe or Context
    BeforeAll {

        $RootPath = Split-Path -Path $PSScriptRoot -Parent

        switch ($BuildTarget) {
            'built'     { $ModulePath = [System.IO.Path]::Combine($RootPath, 'build', $ModuleName, $Version) }
            'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName }
        }

        if (Get-Module -Name $ModuleName) {
            Remove-Module -Name $ModuleName -Force
        }

        $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
        $ModulePsm1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1"

        Import-Module -Name $ModulePsd1 -ErrorAction Stop -ErrorVariable ModuleError *> $null

        $Module = Get-Module -Name $ModuleName | Select-Object * -ExcludeProperty Definition
        $ModuleFiles = Get-ChildItem -Path $ModulePath -File -Recurse

        #Every private & public function file must be exposed by the module
        $SourceFunctions = foreach ($Folder in 'Private', 'Public') {
            Get-ChildItem -Path ([System.IO.Path]::Combine($RootPath, $ModuleName, $Folder)) -Filter '*.ps1' -File -Recurse
        }

        if ($ModuleError) {
            $ModuleError
            exit 1
        }

    }

    AfterAll {

        if (Get-Module -Name $ModuleName) {
            Remove-Module -Name $ModuleName -Force
        }

    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ $ModuleName.psd1 ] general manifest data" {

        It "Manifest [ RootModule ] has valid data" {
            $Module.RootModule | Should -Be 'Celerium.YTdlp.psm1'
        }

        It "Manifest [ ModuleVersion ] has valid data" {
            $Module.Version | Should -BeGreaterOrEqual $Version
        }

        It "Manifest [ GUID ] has valid data" {
            $Module.GUID | Should -Be 'c1294a6e-109c-4428-ada1-040d73477652'
        }

        It "Manifest [ Author ] has valid data" {
            $Module.Author | Should -Be 'David Schulte'
        }

        It "Manifest [ CompanyName ] has valid data" {
            $Module.CompanyName | Should -Be 'Celerium'
        }

        It "Manifest [ Copyright ] has valid data" {
            $Module.Copyright | Should -Be 'https://github.com/Celerium/Celerium.YTdlp/blob/master/LICENSE'
        }

        It "Manifest [ Description ] is not empty" {
            $Module.Description | Should -Not -BeNullOrEmpty
        }

        It "Manifest [ PowerShellVersion ] has valid data" {
            $Module.PowerShellVersion | Should -BeGreaterOrEqual '5.1'
        }

        It "Manifest [ NestedModules ] is empty" {
            ($Module.NestedModules.Name).Count | Should -Be 0
        }

        It "Manifest [ FunctionsToExport ] exposes every function file" {
            ($Module.ExportedCommands.Keys | Sort-Object) | Should -Be ($SourceFunctions.BaseName | Sort-Object)
        }

        It "Manifest [ FunctionsToExport ] exposes both private & public functions" {
            $Module.ExportedFunctions.Keys | Should -Contain 'Get-YTdlpExecutable'
            $Module.ExportedFunctions.Keys | Should -Contain 'Save-YTdlpVideo'
        }

        It "Manifest [ CmdletsToExport ] is empty" {
            ($Module.ExportedCmdlets).Count | Should -Be 0
        }

        It "Manifest [ VariablesToExport ] is empty" {
            ($Module.ExportedVariables).Count | Should -Be 0
        }

        It "Manifest [ AliasesToExport ] is empty" {
            ($Module.ExportedAliases).Count | Should -Be 0
        }

        It "Manifest [ Tags ] has valid data" {
            $Module.PrivateData.PSData.Tags | Should -Contain 'Celerium'
            $Module.PrivateData.PSData.Tags | Should -Contain 'yt-dlp'
            ($Module.PrivateData.PSData.Tags).Count | Should -BeGreaterOrEqual 10
        }

        It "Manifest [ LicenseUri ] has valid data" {
            $Module.LicenseUri | Should -Be 'https://github.com/Celerium/Celerium.YTdlp/blob/master/LICENSE'
        }

        It "Manifest [ ProjectUri ] has valid data" {
            $Module.ProjectUri | Should -Be 'https://github.com/Celerium/Celerium.YTdlp'
        }

        It "Manifest [ IconUri ] has valid data" {
            $Module.IconUri | Should -Be 'https://raw.githubusercontent.com/Celerium/Celerium.YTdlp/refs/heads/main/.github/images/PoSHGallery_Celerium.YTdlp.png'
        }

        It "Manifest [ ReleaseNotes ] has valid data" {
            $Module.ReleaseNotes | Should -Be 'https://github.com/Celerium/Celerium.YTdlp/blob/master/README.md'
        }

        It "Manifest [ HelpInfoUri ] is empty" {
            $Module.HelpInfoUri | Should -BeNullOrEmpty
        }

    }

    Context "[ $ModuleName.psd1 ] module import test" {

        It "Module contains only PowerShell files" {
            ($ModuleFiles | Group-Object Extension).Name.Count | Should -BeLessOrEqual 4
        }

        It "Module files exist" {
            $ModulePsd1 | Should -Exist
            $ModulePsm1 | Should -Exist
        }

        It "Should pass Test-ModuleManifest" {
            $ModulePsd1 | Test-ModuleManifest -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleManifest
            [bool]$ErrorModuleManifest | Should -Be $false
        }

        It "Should import successfully" {
            Import-Module $ModulePsd1 -Force -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleImport
            [bool]$ErrorModuleImport | Should -Be $false
        }

    }

}
