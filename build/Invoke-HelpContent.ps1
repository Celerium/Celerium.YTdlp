<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-HelpContent.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2022-11-26
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Calls the Update-HelpContent function to update module markdown help files

.DESCRIPTION
    The Invoke-HelpContent script calls the Update-HelpContent function to
    update module markdown help files used by GitHub pages

.PARAMETER ModuleName
    The name of the module to update help docs for

    Default value: Celerium.YTdlp

.PARAMETER GithubPageUri
    The github project url to inject into help docs

    Default value: https://celerium.github.io/Celerium.YTdlp

.EXAMPLE
    .\Invoke-HelpContent.ps1

    Updates markdown docs and external help files in the docs folder

.EXAMPLE
    .\Invoke-HelpContent.ps1 -ModuleName Celerium.YTdlp -GithubPageUri "https://celerium.github.io/Celerium.YTdlp"

    Updates markdown docs and external help files in the docs folder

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
#Requires -Modules @{ ModuleName="platyPS"; ModuleVersion="0.14.2" }

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.YTdlp',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$GithubPageUri = 'https://celerium.github.io/Celerium.YTdlp'
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

#Region     [ Prerequisites ]

$StartDate = Get-Date

#EndRegion  [ Prerequisites ]

#Region  [ Update Help ]

try {

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    . (Join-Path -Path $PSScriptRoot -ChildPath 'Update-HelpContent.ps1')

    $Parameters = @{
        ModuleName      = $ModuleName
        HelpDocsPath    = Join-Path -Path $RootPath -ChildPath 'docs'
        CsvFilePath     = [System.IO.Path]::Combine($RootPath, 'docs', 'functions.csv')
        GithubPageUri   = $GithubPageUri
    }

    if ($PSCmdlet.ShouldProcess($Parameters.HelpDocsPath, 'Update help content')) {
        Update-HelpContent @Parameters -Verbose:($VerbosePreference -eq 'Continue')
    }

}
catch {
    Write-Error $_
    exit 1
}

#EndRegion  [ Update Help ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks, Total*, Milli* | Out-String)
