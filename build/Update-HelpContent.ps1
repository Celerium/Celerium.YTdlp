function Update-HelpContent {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-HelpContent.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2022-11-26
        EMAIL:   celerium@Celerium.org
        Updated: 2025-11-11

    TODO:
    Find a better way to make\update the main module file, as of 2022-11 this script double generates markdown files
    See about cross platform cab file generation

.SYNOPSIS
    Updates or creates markdown help files

.DESCRIPTION
    The Update-HelpContent script updates or creates markdown help files which are
    used by both Github pages and as external help.

    The markdown documents created contain metadata that GitHub pages directly use
    to build its entire documentation structure\site.

    The tracking CSV defines which category (GitHub pages parent) every function belongs to.

    The README & contributing guide are synced into the docs folder as the GitHub pages
    home & contributing pages.

    This also generates external XML\cab help files on Windows.

.PARAMETER ModuleName
    The name of the module to generate help documents for

    Example: Celerium.YTdlp

.PARAMETER HelpDocsPath
    Location to store the markdown help docs

    All markdown help docs should be located outside the module folder.
    Reference:
        Yes - "Celerium.YTdlp\docs"
        NO  - "Celerium.YTdlp\Celerium.YTdlp\docs"

    Example: "C:\Celerium\Projects\Celerium.YTdlp\docs"

.PARAMETER CsvFilePath
    Location where the tracking CSV is located including the CSV file name

    The tracking CSV should be located in "Celerium.YTdlp\docs"
    Reference:
        Yes - "Celerium.YTdlp\docs\functions.csv"
        NO  - "Celerium.YTdlp\Celerium.YTdlp\docs\functions.csv"

    Example: "C:\Celerium\Projects\Celerium.YTdlp\docs\functions.csv"

.PARAMETER GithubPageUri
    Base url of the modules github pages

    Example: "https://celerium.github.io/Celerium.YTdlp"

.PARAMETER ShowHelpDocs
    Opens the directory with the HelpDocs when completed

.EXAMPLE
    .\Update-HelpContent.ps1
        -ModuleName Celerium.YTdlp
        -HelpDocsPath "C:\Celerium\Projects\Celerium.YTdlp\docs"
        -CsvFilePath "C:\Celerium\Projects\Celerium.YTdlp\docs\functions.csv"
        -GithubPageUri "https://celerium.github.io/Celerium.YTdlp"

    Updates markdown docs and external help files

    No progress information is sent to the console while the script is running.

.EXAMPLE
    .\Update-HelpContent.ps1
        -ModuleName Celerium.YTdlp
        -HelpDocsPath "C:\Celerium\Projects\Celerium.YTdlp\docs"
        -CsvFilePath "C:\Celerium\Projects\Celerium.YTdlp\docs\functions.csv"
        -GithubPageUri "https://celerium.github.io/Celerium.YTdlp"
        -Verbose

    Updates markdown docs and external help files

    Progress information is sent to the console while the script is running.

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Region  [ Parameters ]

[CmdletBinding()]
param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$HelpDocsPath,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$CsvFilePath,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$GithubPageUri,

        [Parameter(Mandatory = $false)]
        [switch]$ShowHelpDocs
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Configuring prerequisites"

#Region     [ Prerequisites ]

$StartDate = Get-Date

$HelpDocsPath = $HelpDocsPath.TrimEnd('/', '\')
$GithubPageUri = $GithubPageUri.TrimEnd('/', '\')

$ModulePage             = Join-Path -Path $HelpDocsPath -ChildPath "$ModuleName.md"
$TempFolder             = Join-Path -Path $HelpDocsPath -ChildPath 'temp'
$SiteStructureFolder    = Join-Path -Path $HelpDocsPath -ChildPath 'site'
$ExternalHelp           = Join-Path -Path $HelpDocsPath -ChildPath 'en-US'
$ExternalHelpCab        = Join-Path -Path $HelpDocsPath -ChildPath 'cab'

$DocFolders = $HelpDocsPath, $TempFolder, $SiteStructureFolder, $ExternalHelp, $ExternalHelpCab

Try{

    if (Get-Module -Name platyPS -ListAvailable) {
        Import-Module -Name platyPS -Verbose:$false
    }
    else{
        throw 'The platyPS module was not found'
    }

    $RootPath   = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    if (Test-Path -Path $ModulePsd1) {
        Import-Module -Name $ModulePsd1 -Force
        $Commands = Get-Command -Module $ModuleName -ErrorAction Stop | Where-Object { $_.CommandType -eq 'Function' } | Sort-Object Name
    }
    else{
        throw "The [ $ModuleName ] module was not found"
    }

    foreach ($Folder in $DocFolders) {

        if ( ($Folder -ne $HelpDocsPath) -and (Test-Path -Path $Folder -PathType Container) ) {
            Remove-Item -Path $Folder -Force -Recurse
            New-Item -Path $Folder -ItemType Directory > $null
        }
        elseif ( (Test-Path -Path $Folder -PathType Container) -eq $false ) {
            New-Item -Path $Folder -ItemType Directory > $null
        }

    }

    if ( (Test-Path -Path $CsvFilePath -PathType Leaf) -eq $false ) {
        throw "The required CSV file was not found at [ $CsvFilePath ]"
    }
    else{
        $Csv = Import-Csv -Path $CsvFilePath
    }

}
Catch{
    Write-Error $_
    exit 1
}

#EndRegion     [ Prerequisites ]

Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating module document"

#Region     [ Base module help ]

New-MarkdownHelp -Module $ModuleName -WithModulePage -ModulePagePath $ModulePage -OutputFolder $TempFolder -Force > $null

Update-MarkdownHelpModule -Path $TempFolder -RefreshModulePage -ModulePagePath $ModulePage > $null

Remove-Item -Path $TempFolder -Recurse -Force > $null

Write-Verbose " -       - $(Get-Date -Format MM-dd-HH:mm) - Updating module metadata"

#will change when external help is figured out
$DownloadLink = "$GithubPageUri/docs/cab"
$ModuleDescription = 'This PowerShell module acts as a wrapper for the yt-dlp open source audio/video downloader.'

$Content = Get-Content -Path $ModulePage -Raw

    #Add GitHub pages parent
    $Content = $Content -replace 'Module Name', "parent: Home `nModule Name"

    #Adjust module download links
    $Content = $Content -replace '(?<=Download Help Link:).*', " $DownloadLink"

    #Adjust module description
    $Content = $Content.Replace('{{ Fill in the Description }}', $ModuleDescription)

$Content | Set-Content -Path $ModulePage -NoNewline

#EndRegion  [ Base module help ]

Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating [ $( ($Commands | Measure-Object).Count) ] help documents"

#Region     [ Organize Markdown ]

foreach ( $Cmdlet in $Commands ) {

    #Helps avoid files in use by another process error
    Start-Sleep -Milliseconds 250

    $CsvData = $Csv | Where-Object { $_.Function -eq $Cmdlet.Name }

    $Category = $CsvData.Category | Select-Object -Unique
    if ($null -eq $Category) {
        $Category = '_Unique'
        Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - Function not found in the CSV, add [ $($Cmdlet.Name) ] to $CsvFilePath"
    }

    $CategoryPath = Join-Path -Path $SiteStructureFolder -ChildPath $Category
    if ( (Test-Path -Path $CategoryPath -PathType Container) -eq $false ) {

        New-Item -Path $CategoryPath -ItemType Directory > $null

        $CategoryIndex = @"
---
title: $Category
has_children: true
---

## $Category - function help & documentation

Have a look around and if you would like to contribute please read over the [Contributing guide](https://github.com/Celerium/Celerium.YTdlp/blob/master/.github/CONTRIBUTING.md)
"@
        New-Item -Path (Join-Path -Path $CategoryPath -ChildPath 'index.md') -ItemType File -Value $CategoryIndex -Force > $null

    }

    $FunctionPage   = Join-Path -Path $CategoryPath -ChildPath "$($Cmdlet.Name).md"
    $OnlineVersion  = "$GithubPageUri/site/$Category/$($Cmdlet.Name).html"
    $NewMetadata    = @{
        'title'  = $Cmdlet.Name
        'parent' = $Category
    }
    New-MarkdownHelp -Command $Cmdlet -Metadata $NewMetadata -OnlineVersionUrl $OnlineVersion -OutputFolder $CategoryPath -Force > $null

    #Adjust module uri links
    $Content = Get-Content -Path $ModulePage -Raw
    $Content = $Content.Replace("($($Cmdlet.Name).md)", "(site/$Category/$($Cmdlet.Name).md)")
    $Content | Set-Content -Path $ModulePage -NoNewline

    #Adjust module powershell code fence
    $Content = Get-Content -Path $FunctionPage -Raw
    $Content = $Content -replace '(?m)(?<fence>^```)(?=\r?\n\w+)', '${fence}powershell'
    $Content | Set-Content -Path $FunctionPage -NoNewline

}

#EndRegion  [ Organize Markdown ]

Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Syncing README, contributing, & tracking CSV pages"

#Region     [ Site Pages ]

$ReadmePath         = Join-Path -Path $RootPath -ChildPath 'README.md'
$ContributingPath   = [System.IO.Path]::Combine($RootPath, '.github', 'CONTRIBUTING.md')

if (Test-Path -Path $ReadmePath -PathType Leaf) {

    $HomeFrontMatter = @"
---
external help file: $ModuleName-help.xml
Module Name: $ModuleName
online version: https://github.com/Celerium/$ModuleName
schema: 2.0.0
title: Home
has_children: true
layout: default
nav_order: 1
---

"@
    Set-Content -Path (Join-Path -Path $HelpDocsPath -ChildPath 'index.md') -Value ($HomeFrontMatter + (Get-Content -Path $ReadmePath -Raw)) -NoNewline

}

if (Test-Path -Path $ContributingPath -PathType Leaf) {

    $ContributingFrontMatter = @"
---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/$ModuleName/blob/master/.github/CONTRIBUTING.md)

---

"@
    Set-Content -Path (Join-Path -Path $HelpDocsPath -ChildPath 'Contributing.md') -Value ($ContributingFrontMatter + (Get-Content -Path $ContributingPath -Raw)) -NoNewline

}

$CsvColumns     = 'Category', 'Function', 'Example', 'Complete', 'Notes'
$CsvTableRows   = foreach ($Row in $Csv) {
    '|' + (($CsvColumns | ForEach-Object { [string]$Row.$_ }) -join '|') + '|'
}

$TrackingPage = @"
---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions should be added to the tracking CSV when publishing an updated module or documentation version.

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below.

[Tracking CSV](https://github.com/Celerium/$ModuleName/blob/master/docs/functions.csv)

---

## CSV markdown table

|$($CsvColumns -join '|')|
|$((($CsvColumns | ForEach-Object { '---' }) -join '|'))|
$($CsvTableRows -join "`n")
"@
Set-Content -Path (Join-Path -Path $HelpDocsPath -ChildPath 'TrackingCSV.md') -Value $TrackingPage

#EndRegion  [ Site Pages ]

Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Regenerating external help"

#Region     [ External Help ]

if ($IsWindows -or $PSEdition -eq 'Desktop') {

    $HelpFilePaths = (Get-ChildItem -Path $SiteStructureFolder -Include '*.md' -Exclude 'index.md' -Recurse | Sort-Object FullName).FullName

    New-ExternalHelp -Path $HelpFilePaths -OutputPath $ExternalHelp -Force > $null

    New-ExternalHelpCab -CabFilesFolder $ExternalHelp -LandingPagePath $ModulePage -OutputFolder $ExternalHelpCab -IncrementHelpVersion > $null

}
else{
    Write-Warning " -       - $(Get-Date -Format MM-dd-HH:mm) - [ New-ExternalHelpCab ] MakeCab.exe requirement is not compatible at this time"
}

#EndRegion  [ External Help ]

if (Get-Module -Name $ModuleName) {
    Remove-Module -Name $ModuleName -Force -Verbose:$false
}

#Open File Explorer to show doc output
if ($ShowHelpDocs) {
    Invoke-Item $HelpDocsPath
}

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks, Total*, Milli* | Out-String)

}
