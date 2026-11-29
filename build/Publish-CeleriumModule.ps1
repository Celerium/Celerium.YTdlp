<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Publish-CeleriumModule.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-09-11
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:

.SYNOPSIS
    Publishes a PowerShell module to the PowerShell Gallery

.DESCRIPTION
    The Publish-CeleriumModule script publishes a built PowerShell module
    to the PowerShell Gallery

.PARAMETER ModuleName
    The name of the module to publish

    Default value: Celerium.YTdlp

.PARAMETER Version
    The build version to publish

.PARAMETER NuGetApiKey
    The PowerShell Gallery NuGetApiKey with permissions to
    publish modules

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -Version 1.0.0 -NuGetApiKey 12345 -WhatIf -Verbose

    Shows what will happen if a module is pushed to the PowerShell Gallery

.EXAMPLE
    .\Publish-CeleriumModule.ps1 -Version 1.0.0 -NuGetApiKey 12345 -Verbose

    Publishes a PowerShell module to the PowerShell Gallery

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

[CmdletBinding(SupportsShouldProcess)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.YTdlp',

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$NuGetApiKey
)

begin {

    $RootPath   = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath = [System.IO.Path]::Combine($RootPath, 'build', $ModuleName, $Version)
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

}

process {

    try {

        $null = Test-ModuleManifest -Path $ModulePsd1 -ErrorAction Stop

        $PublishParameters = @{
            Path        = $ModulePath
            NuGetApiKey = $NuGetApiKey
            WhatIf      = $WhatIfPreference
        }

        Publish-Module @PublishParameters

    }
    catch {
        Write-Error "The [ $ModuleName ] module failed Test-ModuleManifest or Publish-Module - $($_.Exception.Message)"
        exit 1
    }

}

end {}
