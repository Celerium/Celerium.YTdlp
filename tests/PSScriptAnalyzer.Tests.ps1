<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: PSScriptAnalyzer.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Pester tests for the PSScriptAnalyzer

.DESCRIPTION
    The PSScriptAnalyzer.Tests.ps1 script tests every rule against
    every module file

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\PSScriptAnalyzer.Tests.ps1

    Runs a pester test and outputs simple results

.EXAMPLE
    Invoke-Pester -Path .\tests\PSScriptAnalyzer.Tests.ps1 -Output Detailed

    Runs a pester test and outputs detailed results

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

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

        $ModuleFiles = Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1', '*.psd1' -Recurse |
                        ForEach-Object { @{ Name = $_.Name ; FullName = $_.FullName } }

        $ScriptAnalyzerRules = Get-ScriptAnalyzerRule | ForEach-Object { @{ RuleName = $_.RuleName } }

    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Describe "[ $ModuleName ] module PSScriptAnalyzer tests" {

        Context "[ <Name> ]" -ForEach $ModuleFiles {

            BeforeAll {

                #Analyze each file once instead of once per rule
                $InvokeParameters = @{
                    Path        = $FullName
                    ExcludeRule = 'PSUseSingularNouns', 'PSAvoidUsingConvertToSecureStringWithPlainText', 'PSAvoidUsingPlainTextForPassword', 'PSAvoidUsingUsernameAndPasswordParams'
                    Severity    = 'Warning', 'Error'
                }
                $FileResults = @(Invoke-ScriptAnalyzer @InvokeParameters)

            }

            It "Should pass rule [ <RuleName> ]" -ForEach $ScriptAnalyzerRules {

                $RuleResults = @($FileResults | Where-Object { $_.RuleName -eq $RuleName })
                $Details = ($RuleResults | ForEach-Object { "Line $($_.Line) - $($_.Message)" }) -join '; '

                $RuleResults.Count | Should -Be 0 -Because $Details

            }

        }

    }

}
