---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Download/Save-YTdlpVideo.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Download
PlatyPS schema version: 2024-05-01
title: Save-YTdlpVideo
---

# Save-YTdlpVideo

## SYNOPSIS

Downloads a video using the highest quality settings

## SYNTAX

### __AllParameterSets

```
Save-YTdlpVideo [-Url] <string[]> [-OutputPath <string>] [-OutputTemplate <string>]
 [-MergeOutputFormat <string>] [-FormatSort <string>] [-ConcurrentFragments <int>] [-NoOverwrites]
 [-NoPlaylist] [-EmbedSubtitles] [-SubtitleLanguages <string[]>] [-CookiesFromBrowser <string>]
 [-ExecutablePath <string>] [-FfmpegLocation <string>] [-AdditionalArguments <string[]>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Save-YTdlpVideo function downloads a video using the highest quality settings.

The following yt-dlp options are used:
    --format "bestvideo*+bestaudio/best"
    --format-sort "res,fps,hdr,vcodec,acodec,br"
    --merge-output-format mkv
    --concurrent-fragments 12
    --embed-metadata --embed-chapters --embed-thumbnail --convert-thumbnails jpg

FFmpeg is required to merge the video & audio streams, use Install-YTdlp to
install yt-dlp along with FFmpeg using winget.

## EXAMPLES

### EXAMPLE 1

```powershell
Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'
```

Downloads the video using the highest settings into the current directory

### EXAMPLE 2

```powershell
Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Videos' -MergeOutputFormat mp4 -NoPlaylist
```

Downloads the video, merges it into a mp4, & saves it to C:\Videos

### EXAMPLE 3

```powershell
'https://www.youtube.com/watch?v=cE0wfjsybIQ' | Save-YTdlpVideo -WhatIf
```

Shows the yt-dlp command line that would be run without downloading anything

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

### -ConcurrentFragments

The number of fragments of a DASH/HLS video to download concurrently

Default value: 12

```yaml
Type: System.Int32
DefaultValue: 12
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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -EmbedSubtitles

Embed subtitles in the file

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

### -FfmpegLocation

The location of the ffmpeg binary or its directory

Only needed when ffmpeg is not found on the PATH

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

### -FormatSort

Sort order used to pick the best format

Default value: res,fps,hdr,vcodec,acodec,br

```yaml
Type: System.String
DefaultValue: res,fps,hdr,vcodec,acodec,br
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

### -MergeOutputFormat

Container used when video & audio streams are merged

mkv supports every codec so it is the default to avoid re-encoding

Default value: mkv

Allowed values:
    'avi', 'flv', 'mkv', 'mov', 'mp4', 'webm'

```yaml
Type: System.String
DefaultValue: mkv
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

### -NoOverwrites

Do not overwrite files that already exist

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

### -NoPlaylist

Download only the video if the URL refers to a video & a playlist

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

### -OutputPath

The directory files are saved to

Default value: The current PowerShell location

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

### -OutputTemplate

The yt-dlp output filename template

Default value: %(title)s.%(ext)s

```yaml
Type: System.String
DefaultValue: '%(title)s.%(ext)s'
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

### -SubtitleLanguages

The subtitle languages to download

Example: en.*,ja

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

### -Url

One or more URLs of the videos to download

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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

### System.String[]

## OUTPUTS

### System.IO.FileInfo

## NOTES

Copyright 1990-2026 Celerium

NAME: Save-YTdlpVideo
Type: Public

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp#format-selection](https://github.com/yt-dlp/yt-dlp#format-selection)
- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
