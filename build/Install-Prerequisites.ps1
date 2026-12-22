<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Install-Prerequisites.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Installs the prerequisites needed to build and test a Celerium PowerShell project.

.DESCRIPTION
    The Install-Prerequisites script installs the latest version of the
    prerequisites needed to build and test a Celerium PowerShell project.

    The various prerequisites required allow for the automation of documentation,
    GitHub workflows, Pester testing, PowerShell module setup and much more.

.PARAMETER Modules
    Defines one or more modules to install

    Default value: ModuleBuilder, Pester, platyPS, Microsoft.PowerShell.PlatyPS, PSScriptAnalyzer, Microsoft.PowerShell.PSResourceGet

.PARAMETER Update
    Update the modules if they are already installed

.EXAMPLE
    .\Install-Prerequisites.ps1

    Installs the latest version of the prerequisites needed to build and test a Celerium PowerShell project.

    No progress information is sent to the console while the script is running.

.EXAMPLE
    .\Install-Prerequisites.ps1 -Update -Verbose

    Installs missing prerequisites and updates the ones already installed to the latest version.

    Progress information is sent to the console while the script is running.

.INPUTS
    Modules[string]

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region  [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param(
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Modules = @('ModuleBuilder', 'Pester', 'platyPS', 'Microsoft.PowerShell.PlatyPS', 'PSScriptAnalyzer', 'Microsoft.PowerShell.PSResourceGet'),

        [Parameter(Mandatory = $false)]
        [switch]$Update
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

#Region     [ Prerequisites ]

$StartDate = Get-Date

#Windows PowerShell 5.1 does not always negotiate TLS 1.2 which the PowerShell Gallery requires
if ($PSEdition -eq 'Desktop') {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
}

#EndRegion  [ Prerequisites ]

Write-Verbose " - (1/2) - $(Get-Date -Format MM-dd-HH:mm) - Finding modules"

#Region     [ Main Code ]

$ValidModules = [System.Collections.Generic.List[object]]::new()
foreach ($Module in $Modules) {

    $FoundModule = Find-Module -Name $Module -ErrorAction SilentlyContinue
    if ($FoundModule) {
        $ValidModules.Add($FoundModule) > $null
    }
    else { Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ $Module ] is not valid or was not found" }

}

if (-not $ValidModules) {
    Write-Error " -       - $(Get-Date -Format MM-dd-HH:mm) - No valid modules found at this time"
    exit 1
}

Write-Verbose " - (2/2) - $(Get-Date -Format MM-dd-HH:mm) - Installing modules"

foreach ($ValidModule in $ValidModules) {

    #Runner images ship older modules (e.g. Pester 5.x) so CI uses -Update to get the latest published version
    $InstalledModule = Get-Module -Name $ValidModule.Name -ListAvailable | Sort-Object Version -Descending | Select-Object -First 1

    if ($null -eq $InstalledModule) {

        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Installing [ $($ValidModule.Name) | $($ValidModule.Version) ]"

        if ($PSCmdlet.ShouldProcess($ValidModule.Name, "Install version $($ValidModule.Version)")) {
            Install-Module -Name $ValidModule.Name -RequiredVersion $ValidModule.Version -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck
        }

    }
    elseif ($Update -and [version]$InstalledModule.Version -lt [version]$ValidModule.Version) {

        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Updating [ $($ValidModule.Name) | $($InstalledModule.Version) --> $($ValidModule.Version) ]"

        if ($PSCmdlet.ShouldProcess($ValidModule.Name, "Update to version $($ValidModule.Version)")) {
            Install-Module -Name $ValidModule.Name -RequiredVersion $ValidModule.Version -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck
        }

    }
    else {
        Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Already installed [ $($ValidModule.Name) | $($InstalledModule.Version) ]"
    }

}

#EndRegion  [ Main Code ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks, Total*, Milli* | Out-String)
