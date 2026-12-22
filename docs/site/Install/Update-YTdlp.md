---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Install/Update-YTdlp.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Install
PlatyPS schema version: 2024-05-01
title: Update-YTdlp
---

# Update-YTdlp

## SYNOPSIS

Updates yt-dlp to the latest stable version

## SYNTAX

### __AllParameterSets

```
Update-YTdlp [[-ExecutablePath] <string>] [[-Method] <string>] [-Force] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Update-YTdlp function compares the local yt-dlp version to the latest stable
release on GitHub & updates the local installation when a newer version exists.

Update methods:
    Winget     - Uses [ winget upgrade ] (default on Windows)
    SelfUpdate - Uses [ yt-dlp --update-to stable ] (default on Linux & macOS)

The winget repository is updated by a community process & can trail a GitHub release
by a few hours.
When that happens a warning is shown & the update can be run again later.

## EXAMPLES

### EXAMPLE 1

```powershell
Update-YTdlp
```

Updates yt-dlp only if a newer stable version has been released

### EXAMPLE 2

```powershell
Update-YTdlp -Method SelfUpdate
```

Updates yt-dlp using its built-in updater

### EXAMPLE 3

```powershell
Update-YTdlp -WhatIf
```

Shows what would happen without updating anything

## PARAMETERS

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

### -ExecutablePath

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

### -Force

Run the update even if the local version is already the latest stable version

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

### -Method

Defines how yt-dlp is updated

Default value: Auto

Allowed values:
    'Auto', 'Winget', 'SelfUpdate'

```yaml
Type: System.String
DefaultValue: Auto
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

### N/A

## OUTPUTS

### Celerium.YTdlp.Version

## NOTES

Copyright 1990-2026 Celerium

NAME: Update-YTdlp
Type: Public

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp#update](https://github.com/yt-dlp/yt-dlp#update)
- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
