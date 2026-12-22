---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Information/Get-YTdlpVideoInfo.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Information
PlatyPS schema version: 2024-05-01
title: Get-YTdlpVideoInfo
---

# Get-YTdlpVideoInfo

## SYNOPSIS

Gets the metadata of a video without downloading it

## SYNTAX

### __AllParameterSets

```
Get-YTdlpVideoInfo [-Url] <string[]> [-NoPlaylist] [-CookiesFromBrowser <string>]
 [-ExecutablePath <string>] [-AdditionalArguments <string[]>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-YTdlpVideoInfo function gets the metadata of a video, such as the title,
uploader, duration, & available formats, as a PowerShell object without downloading
the video.
It uses the yt-dlp --dump-single-json option.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-YTdlpVideoInfo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'
```

Returns the metadata of the video

### EXAMPLE 2

```powershell
(Get-YTdlpVideoInfo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ').formats | Select-Object format_id, resolution, vcodec, acodec
```

Lists the formats available for the video

## PARAMETERS

### -AdditionalArguments

Any additional raw yt-dlp command line arguments

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -CookiesFromBrowser

The browser to load cookies from

Example: firefox or chrome:Profile 1

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ExecutablePath

Defines an explicit path to the yt-dlp executable

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoPlaylist

Only get the video if the URL refers to a video & a playlist

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Url

One or more URLs to get metadata for

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- Uri
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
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

### System.String

### System.String[]

## OUTPUTS

### System.Management.Automation.PSCustomObject

### System.Management.Automation.PSObject

## NOTES

Copyright 1990-2026 Celerium

NAME: Get-YTdlpVideoInfo
Type: Public

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp#output-template](https://github.com/yt-dlp/yt-dlp#output-template)
- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
