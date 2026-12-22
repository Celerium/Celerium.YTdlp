---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Download/Save-YTdlpAudio.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Download
PlatyPS schema version: 2024-05-01
title: Save-YTdlpAudio
---

# Save-YTdlpAudio

## SYNOPSIS

Downloads a video as an audio file using the highest quality settings

## SYNTAX

### __AllParameterSets

```
Save-YTdlpAudio [-Url] <string[]> [-OutputPath <string>] [-OutputTemplate <string>]
 [-AudioFormat <string>] [-AudioQuality <string>] [-ConcurrentFragments <int>] [-NoOverwrites]
 [-NoPlaylist] [-CookiesFromBrowser <string>] [-ExecutablePath <string>] [-FfmpegLocation <string>]
 [-AdditionalArguments <string[]>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Save-YTdlpAudio function downloads the best available audio of a video &
converts it to an audio format such as mp3 using the highest quality settings.

The following yt-dlp options are used:
    --format "bestaudio/best"
    --extract-audio --audio-format mp3 --audio-quality 0
    --concurrent-fragments 12
    --embed-metadata --embed-thumbnail --convert-thumbnails jpg

FFmpeg is required to convert the audio, use Install-YTdlp to
install yt-dlp along with FFmpeg using winget.

## EXAMPLES

### EXAMPLE 1

```powershell
Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'
```

Downloads the audio of the video as the highest quality mp3 into the current directory

### EXAMPLE 2

```powershell
Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -AudioFormat flac -OutputPath 'C:\Music' -NoOverwrites -Verbose
```

Downloads the audio as a flac file, saves it to C:\Music, & skips files that already exist

### EXAMPLE 3

```powershell
'https://www.youtube.com/watch?v=cE0wfjsybIQ' | Save-YTdlpAudio -WhatIf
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

### -AudioFormat

The audio format to convert to

Default value: mp3

Allowed values:
    'best', 'aac', 'alac', 'flac', 'm4a', 'mp3', 'opus', 'vorbis', 'wav'

```yaml
Type: System.String
DefaultValue: mp3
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

### -AudioQuality

A value from 0 (best) to 10 (worst) for variable bitrate, or a bitrate such as 320K

Default value: 0

```yaml
Type: System.String
DefaultValue: 0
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

NAME: Save-YTdlpAudio
Type: Public

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp#post-processing-options](https://github.com/yt-dlp/yt-dlp#post-processing-options)
- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
