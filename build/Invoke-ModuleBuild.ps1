<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-ModuleBuild.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Builds & prepares a PowerShell module for deployment

.DESCRIPTION
    The Invoke-ModuleBuild.ps1 script builds & prepares a PowerShell
    module for deployment.

    Every function in the Private & Public folders is compiled into a
    single module file & exposed by the built module.

.PARAMETER ModuleName
    The name of the module to build

    Default value: Celerium.YTdlp

.PARAMETER Version
    The module version (must be a valid System.Version such as PowerShell supports for modules)

    Default value: The ModuleVersion defined in the module manifest

.PARAMETER UnversionedOutputDirectory
    Overrides the VersionedOutputDirectory, producing an OutputDirectory without a version number as the last folder

.EXAMPLE
    .\Invoke-ModuleBuild.ps1 -Version 1.2.3

    Compiles the module files located in ..\ModuleName and builds
    a combined module in ...\build\ModuleName\1.2.3

.EXAMPLE
    .\Invoke-ModuleBuild.ps1

    Compiles the module using the version defined in the module manifest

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
#Requires -Modules @{ ModuleName="ModuleBuilder"; ModuleVersion="3.2.18" }

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.YTdlp',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Version,

        [Parameter(Mandatory = $false)]
        [switch]$UnversionedOutputDirectory
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

#Region     [ Prerequisites ]

$StartDate = Get-Date

#EndRegion  [ Prerequisites ]

#Region     [ Build Module ]

try {

    $RootPath           = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath         = Join-Path -Path $RootPath -ChildPath $ModuleName
    $SourcePath         = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
    $OutputDirectory    = Join-Path -Path $RootPath -ChildPath 'build'

    if (-not $Version) {
        $Version = (Import-PowerShellDataFile -Path $SourcePath).ModuleVersion
    }

    $BuildParameters = @{
        SourcePath                  = $SourcePath
        OutputDirectory             = $OutputDirectory
        Version                     = $Version
        PublicFilter                = 'Private/*.ps1', 'Public/*.ps1'
        UnversionedOutputDirectory  = $UnversionedOutputDirectory
    }

    if ($PSCmdlet.ShouldProcess("$ModuleName $Version", 'Build module')) {
        Build-Module @BuildParameters -Verbose:($VerbosePreference -eq 'Continue')
    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Build Module ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks, Total*, Milli* | Out-String)
