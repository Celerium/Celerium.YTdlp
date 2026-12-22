---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Internal/Get-YTdlpLatestRelease.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-YTdlpLatestRelease
---

# Get-YTdlpLatestRelease

## SYNOPSIS

Gets the latest stable yt-dlp release from GitHub

## SYNTAX

### __AllParameterSets

```
Get-YTdlpLatestRelease [[-Repository] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-YTdlpLatestRelease function queries the GitHub releases API of the
yt-dlp project for the latest stable release.
The GitHub "latest" release
never includes pre-releases, drafts, or the separate nightly & master builds.

When the GITHUB_TOKEN environment variable is present it is used to avoid
the low anonymous API rate limit, which is helpful on shared CI runners.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-YTdlpLatestRelease
```

Returns the version, release url, publish date, & asset names of the latest stable release

## PARAMETERS

### -Repository

The GitHub repository to query

Default value: yt-dlp/yt-dlp

```yaml
Type: System.String
DefaultValue: yt-dlp/yt-dlp
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### N/A

## OUTPUTS

### System.Management.Automation.PSCustomObject

### System.Management.Automation.PSObject

## NOTES

Copyright 1990-2026 Celerium

NAME: Get-YTdlpLatestRelease
Type: Private

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp/releases/latest](https://github.com/yt-dlp/yt-dlp/releases/latest)
