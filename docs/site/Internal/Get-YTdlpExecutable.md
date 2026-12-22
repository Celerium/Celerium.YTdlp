---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Internal/Get-YTdlpExecutable.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Internal
PlatyPS schema version: 2024-05-01
title: Get-YTdlpExecutable
---

# Get-YTdlpExecutable

## SYNOPSIS

Finds the yt-dlp executable

## SYNTAX

### __AllParameterSets

```
Get-YTdlpExecutable [[-Path] <string>] [-ErrorIfMissing] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-YTdlpExecutable function finds the yt-dlp executable.
If a path
is supplied it is validated, otherwise the PATH is searched & on Windows the
default winget locations are checked as well because a freshly installed winget
package is not always on the PATH of the current session.

## EXAMPLES

### EXAMPLE 1

```powershell
Get-YTdlpExecutable
```

Returns the full path to yt-dlp or nothing if yt-dlp is not installed

### EXAMPLE 2

```powershell
Get-YTdlpExecutable -ErrorIfMissing
```

Returns the full path to yt-dlp or throws an error if yt-dlp is not installed

## PARAMETERS

### -ErrorIfMissing

Throws an error instead of returning nothing when the executable is not found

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

### -Path

Defines an explicit path to the yt-dlp executable

```yaml
Type: System.String
DefaultValue: ''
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

### System.String

## NOTES

Copyright 1990-2026 Celerium

NAME: Get-YTdlpExecutable
Type: Private

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
