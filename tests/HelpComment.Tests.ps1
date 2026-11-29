<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: HelpComment.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:
    Huge thank you to LazyWinAdmin, Vexx32, & JeffBrown for their blog posts!

.SYNOPSIS
    Pester tests for the PowerShell help comments

.DESCRIPTION
    Pester tests for the PowerShell help comments of every function in the module.

    Tests that check if a link is reachable are tagged with [ Online ].

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\HelpComment.Tests.ps1 -Output Detailed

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

        $RootPath = Split-Path -Path $PSScriptRoot -Parent
        $PesterTestName = (Get-Item -Path $PSCommandPath).Name

        switch ($BuildTarget) {
            'built'     { $ModulePath = [System.IO.Path]::Combine($RootPath, 'build', $ModuleName, $Version) }
            'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName }
        }

        if (Get-Module -Name $ModuleName) {
            Remove-Module -Name $ModuleName -Force
        }

        $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

        Import-Module -Name $ModulePsd1 -ErrorAction Stop -ErrorVariable ModuleError *> $null

        if ($ModuleError) {
            $ModuleError
            exit 1
        }

        $ShouldProcessParameters = 'WhatIf', 'Confirm'
        $ModuleFunctions = (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Sort-Object

        $FunctionHelp = foreach ($FunctionName in $ModuleFunctions) {

            $HelpFunction = Get-Help -Name $FunctionName -Full

            $HelpParameters = @(
                Get-Help -Name $FunctionName -Parameter * -ErrorAction Ignore |
                    Where-Object { $_.Name -and $_.Name -notin $ShouldProcessParameters } |
                        ForEach-Object { @{ Name = $_.Name ; Description = $_.Description.Text } }
            )

            $HelpExamples = @(
                $HelpFunction.Examples.Example |
                    ForEach-Object { @{ Title = $_.Title -replace '-', '' ; Code = $_.Code ; Remarks = $_.Remarks.Text } }
            )

            @{
                FunctionName    = $FunctionName
                HelpFunction    = $HelpFunction
                HelpParameters  = $HelpParameters
                HelpExamples    = $HelpExamples
            }

        }

    }

    AfterAll {

        if (Get-Module -Name $ModuleName) {
            Remove-Module -Name $ModuleName -Force
        }

    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Describe "[ $ModuleName ] module help tests" {

        Context "[ <FunctionName> ]" -ForEach $FunctionHelp {

            It "[ <FunctionName> ] contains comment based help" {
                $HelpFunction | Should -Not -BeNullOrEmpty
            }

            It "[ <FunctionName> ] contains a synopsis" {
                $HelpFunction.Synopsis | Should -Not -BeNullOrEmpty
            }

            It "[ <FunctionName> ] contains a description" {
                $HelpFunction.Description | Should -Not -BeNullOrEmpty
            }

            It "[ <FunctionName> ] contains at least one usage example" {
                $HelpFunction.Examples | Should -Not -BeNullOrEmpty
                ($HelpFunction.Examples.Example | Measure-Object).Count | Should -BeGreaterOrEqual 1
            }

            It "[ <FunctionName> ] contains a note" {
                $HelpFunction.alertSet.alert.text -split '\n' | Should -Not -BeNullOrEmpty
            }

            It "[ <FunctionName> ] contains a link" {
                $HelpFunction.relatedLinks.navigationLink.uri | Should -Not -BeNullOrEmpty
            }

            It "[ <FunctionName> ] links should return 200" -Tag 'Online' {

                foreach ($Uri in $HelpFunction.relatedLinks.navigationLink.uri) {

                    try {
                        $Link = Invoke-WebRequest -Uri $Uri -UseBasicParsing -ErrorAction Stop
                    }
                    catch {
                        Write-Warning "Bad Uri - [ $Uri ]"
                        throw
                    }

                    $Link.StatusCode | Should -Be 200

                }

            }

            if ($HelpParameters.Count -eq 0) {

                It "[ <FunctionName> ] - Parameter has a description -" {
                    Set-ItResult -Skipped -Because 'there are no parameters in this function'
                }

            }
            else {

                It "[ <FunctionName> ] - Parameter has a description - [ <Name> ]" -ForEach $HelpParameters {
                    $Description | Should -Not -BeNullOrEmpty -Because "[ $Name ] should have a description!"
                }

            }

            It "[ <FunctionName> ] - Example has example code & description - [ <Title> ]" -ForEach $HelpExamples {
                $Code | Should -Not -BeNullOrEmpty -Because "[ $Title ] should have example code!"
                $Remarks | Should -Not -BeNullOrEmpty -Because "[ $Title ] should have a description!"
            }

        }

    }

}
