---
document type: cmdlet
external help file: Celerium.YTdlp-Help.xml
HelpUri: https://celerium.github.io/Celerium.YTdlp/site/Internal/ConvertTo-YTdlpArgumentString.html
Locale: en-US
Module Name: Celerium.YTdlp
parent: Internal
PlatyPS schema version: 2024-05-01
title: ConvertTo-YTdlpArgumentString
---

# ConvertTo-YTdlpArgumentString

## SYNOPSIS

Converts an array of arguments into a single command line string

## SYNTAX

### __AllParameterSets

```
ConvertTo-YTdlpArgumentString [-Argument] <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The ConvertTo-YTdlpArgumentString function converts an array of arguments into a
single command line string which is safe to hand to System.Diagnostics.Process.

Windows PowerShell 5.1 (.NET Framework) does not support ProcessStartInfo.ArgumentList
so every argument is quoted & escaped using the CommandLineToArgvW rules which
are also understood by .NET on Linux & macOS.

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-YTdlpArgumentString -Argument '--output', '%(title)s - %(id)s.%(ext)s'
```

Returns: --output "%(title)s - %(id)s.%(ext)s"

## PARAMETERS

### -Argument

One or more arguments to convert

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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

### System.String[]

## OUTPUTS

### System.String

## NOTES

Copyright 1990-2026 Celerium

NAME: ConvertTo-YTdlpArgumentString
Type: Private

    AUTHOR:  David Schulte
    DATE:    2025-11-11
    EMAIL:   celerium@Celerium.org

TODO:


## RELATED LINKS

- [https://github.com/Celerium/Celerium.YTdlp](https://github.com/Celerium/Celerium.YTdlp)
