---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Internal/Invoke-YTdlpProcess.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Internal
PlatyPS schema version: 2024-05-01
title: Invoke-YTdlpProcess
---

# Invoke-YTdlpProcess

## SYNOPSIS

Runs an executable & streams its output

## SYNTAX

### __AllParameterSets

```
Invoke-YTdlpProcess [-FilePath] <string> [[-ArgumentList] <string[]>] [[-IgnoreExitCode] <int[]>]
 [-CaptureOutput] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Invoke-YTdlpProcess function runs an executable using System.Diagnostics.Process
so that the behavior is identical in Windows PowerShell 5.1 & PowerShell 7+ on
Windows, Linux, & macOS.

- Output is read as UTF-8 so non-ASCII video titles are not corrupted
- Standard output is streamed as it arrives, either to the information stream or to the pipeline
- Standard error is converted to warning, verbose, & error messages
- A non-zero exit code throws an error

The information stream is only visible when $InformationPreference is Continue,
Invoke-YTdlp sets it unless -InformationAction is supplied by the caller.

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-YTdlpProcess -FilePath 'C:\yt-dlp.exe' -ArgumentList '--version' -CaptureOutput
```

Runs yt-dlp --version & returns the output

## PARAMETERS

### -ArgumentList

The arguments to pass to the executable

```yaml
Type: System.String[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -CaptureOutput

Returns the standard output lines to the pipeline instead of writing them to the information stream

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

### -FilePath

The full path to the executable to run

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -IgnoreExitCode

Defines exit codes which should not be treated as an error

```yaml
Type: System.Int32[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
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

NAME: Invoke-YTdlpProcess
Type: Private

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
