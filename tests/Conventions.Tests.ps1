<#
.SYNOPSIS
    Pester tests for the project naming conventions

.DESCRIPTION
    Pester tests which use the PowerShell abstract syntax tree to make sure that every
    parameter & variable that is declared by the module, build scripts, examples, &
    tests uses PascalCase.

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\Conventions.Tests.ps1 -Output Detailed

    Runs a pester test and outputs detailed results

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

    $RootPath = Split-Path -Path $PSScriptRoot -Parent

    switch ($BuildTarget) {
        'built'     { $ModulePath = [System.IO.Path]::Combine($RootPath, 'build', $ModuleName, $Version) }
        'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName }
    }

    $ScriptPaths = @(
        $ModulePath
        Join-Path -Path $RootPath -ChildPath 'build'
        Join-Path -Path $RootPath -ChildPath 'examples'
        Join-Path -Path $RootPath -ChildPath 'tests'
    )

    #The build folder also contains the built modules which are tested through the module path
    $ScriptFiles = foreach ($ScriptPath in $ScriptPaths) {

        if (Test-Path -Path $ScriptPath) {
            Get-ChildItem -Path $ScriptPath -Include '*.ps1', '*.psm1' -Recurse -File |
                Where-Object { $_.FullName -notmatch '[\\/]build[\\/]Celerium\.YTdlp[\\/]' -or $ScriptPath -eq $ModulePath }
        }

    }

    $ScriptFiles = @($ScriptFiles | Sort-Object FullName -Unique | ForEach-Object { @{ Name = $_.Name ; FullName = $_.FullName } })

}

BeforeAll {

    function Get-DeclaredVariableName {
        param ([string]$Path)

        $Tokens = $null
        $ParseErrors = $null
        $Ast = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$Tokens, [ref]$ParseErrors)

        $Names = [System.Collections.Generic.List[string]]::new()

        #Parameters
        $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.ParameterAst] }, $true) |
            ForEach-Object { $Names.Add($_.Name.VariablePath.UserPath) }

        #Assignments
        $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true) |
            ForEach-Object {
                $_.Left.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.VariableExpressionAst] }, $true) |
                    ForEach-Object { $Names.Add($_.VariablePath.UserPath) }
            }

        #Loop variables
        $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.ForEachStatementAst] }, $true) |
            ForEach-Object { $Names.Add($_.Variable.VariablePath.UserPath) }

        $Names | ForEach-Object { $_ -replace '^(script|global|local|private|using):', '' } | Where-Object { $_ -notmatch '^(env|Env):' -and $_ -ne 'null' } | Sort-Object -Unique
    }

}

Describe "[ $BuildTarget ] PascalCase parameters & variables" {

    Context "[ <Name> ]" -ForEach $ScriptFiles {

        It "Declares only PascalCase parameters & variables" {

            $Invalid = @(Get-DeclaredVariableName -Path $FullName | Where-Object { $_ -cnotmatch '^[A-Z][A-Za-z0-9]*$' -and $_ -ne '_' })

            $Invalid | Should -BeNullOrEmpty -Because "these are not PascalCase: $($Invalid -join ', ')"

        }

    }

}
