---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Install/Install-YTdlp.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Install
PlatyPS schema version: 2024-05-01
title: Install-YTdlp
---

# Install-YTdlp

## SYNOPSIS

Installs yt-dlp using winget

## SYNTAX

### __AllParameterSets

```
Install-YTdlp [-Force] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Install-YTdlp function installs yt-dlp using the Windows Package Manager (winget)
package [ yt-dlp.yt-dlp ].

The winget package declares FFmpeg & Deno as dependencies so they are installed
alongside yt-dlp.
FFmpeg is required to merge video & audio streams, convert audio,
& embed metadata.
A JavaScript runtime is required by some sites.

winget is only available on Windows.
On Linux & macOS install yt-dlp with the package
manager of the platform, for example [ brew install yt-dlp ].

The current session PATH is not always updated by winget, the module also searches
the default winget locations so the other functions work immediately after install.

## EXAMPLES

### EXAMPLE 1

```powershell
Install-YTdlp
```

Installs yt-dlp using winget if it is not already installed

### EXAMPLE 2

```powershell
Install-YTdlp -Force -Verbose
```

Reinstalls yt-dlp using winget & shows the winget command that is run

### EXAMPLE 3

```powershell
Install-YTdlp -WhatIf
```

Shows what would happen without installing anything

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

### -Force

Reinstall yt-dlp even if it is already installed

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

NAME: Install-YTdlp
Type: Public

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/yt-dlp/yt-dlp/wiki/Installation](https://github.com/yt-dlp/yt-dlp/wiki/Installation)
- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
