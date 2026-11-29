<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-PesterTests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Invoke Pester tests against all functions in a module

.DESCRIPTION
    Invoke Pester tests against all functions in a module.

    Tests tagged with [ Online ] need internet access & tests tagged with
    [ Integration ] need yt-dlp installed. Use -ExcludeTag to skip them.

    The script throws an error if any test fails so it can be used in a pipeline.

.PARAMETER ModuleName
    The name of the local module to import

    Default value: Celerium.YTdlp

.PARAMETER Version
    The version of the local module to import

    Default value: The ModuleVersion defined in the module manifest

.PARAMETER IncludeTag
    Tags to run tests against

.PARAMETER ExcludeTag
    Tags associated to test to skip

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Default value: notBuilt

    Allowed values:
        'built', 'notBuilt'

.PARAMETER Output
    How detailed should the pester output be

    Default value: Normal

    Allowed values:
        'Detailed', 'Diagnostic', 'Minimal', 'None', 'Normal'

.EXAMPLE
    .\Invoke-PesterTests.ps1 -ModuleName Celerium.YTdlp -Version 1.2.3

    Runs various pester tests against all functions in the module
    and outputs the results to the console.

    An XML of the tests is also output to the build directory

.EXAMPLE
    .\Invoke-PesterTests.ps1 -BuildTarget built -ExcludeTag Online, Integration

    Runs the pester tests against the built version of the module without
    the tests that require internet access or an installed yt-dlp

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

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.YTdlp',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [string[]]$IncludeTag = @(),

    [Parameter(Mandatory = $false)]
    [string[]]$ExcludeTag = 'PLACEHOLDER',

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt',

    [Parameter(Mandatory = $false)]
    [ValidateSet('Detailed', 'Diagnostic', 'Minimal', 'None', 'Normal')]
    [string]$Output = 'Normal'
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

try {

    $RootPath   = Split-Path -Path $PSScriptRoot -Parent
    $TestPath   = Join-Path -Path $RootPath -ChildPath 'tests'

    if (-not $Version) {
        $Version = (Import-PowerShellDataFile -Path ([System.IO.Path]::Combine($RootPath, $ModuleName, "$ModuleName.psd1"))).ModuleVersion
    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Prerequisites ]

#Region     [ Pester Configuration ]

$PesterContainerParameters = @{
    ModuleName  = $ModuleName
    Version     = $Version
    BuildTarget = $BuildTarget
}
$PesterContainer = New-PesterContainer -Path $TestPath -Data $PesterContainerParameters

$PesterOptions = @{

    Run = @{
        Container = $PesterContainer
        PassThru = $true
    }

    Filter = @{
        Tag = $IncludeTag
        ExcludeTag = $ExcludeTag
    }

    TestResult = @{
        Enabled = $true
        OutputFormat = 'NUnitXml'
        OutputPath = [System.IO.Path]::Combine($RootPath, 'build', "$($ModuleName)_$($BuildTarget)_Results.xml")
        OutputEncoding = 'UTF8'
    }

    Should = @{
        ErrorAction = 'Continue'
    }

    Output = @{
        Verbosity = $Output
    }

}

$PesterConfiguration = New-PesterConfiguration -Hashtable $PesterOptions

#EndRegion  [ Pester Configuration ]

#Region     [ Pester Invoke ]

$PesterResults = Invoke-Pester -Configuration $PesterConfiguration
Set-Variable -Name Invoke_PesterResults -Value $PesterResults -Scope Global -Force

if ($PesterResults.FailedCount -gt 0 -or $PesterResults.Result -eq 'Failed') {
    throw "Pester failed [ $($PesterResults.FailedCount) ] tests"
}

#EndRegion  [ Pester Invoke ]
