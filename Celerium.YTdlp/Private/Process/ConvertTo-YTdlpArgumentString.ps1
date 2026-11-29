function ConvertTo-YTdlpArgumentString {
<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: ConvertTo-YTdlpArgumentString
    Type: Private

        AUTHOR:  David Schulte
        DATE:    2025-11-11
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Converts an array of arguments into a single command line string

.DESCRIPTION
    The ConvertTo-YTdlpArgumentString function converts an array of arguments into a
    single command line string which is safe to hand to System.Diagnostics.Process.

    Windows PowerShell 5.1 (.NET Framework) does not support ProcessStartInfo.ArgumentList
    so every argument is quoted & escaped using the CommandLineToArgvW rules which
    are also understood by .NET on Linux & macOS.

.PARAMETER Argument
    One or more arguments to convert

.EXAMPLE
    ConvertTo-YTdlpArgumentString -Argument '--output', '%(title)s - %(id)s.%(ext)s'

    Returns: --output "%(title)s - %(id)s.%(ext)s"

.INPUTS
    System.String[]

.OUTPUTS
    System.String

.LINK
    https://github.com/Celerium/Celerium.YTdlp
#>

    [CmdletBinding()]
    [OutputType([string])]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [AllowEmptyString()]
        [string[]]$Argument
    )

    begin {
        $QuotedArguments = [System.Collections.Generic.List[string]]::new()
    }

    process {

        foreach ($Item in $Argument) {

            if ($Item.Length -eq 0) {
                $QuotedArguments.Add('""')
            }
            elseif ($Item -notmatch '[\s"]') {
                $QuotedArguments.Add($Item)
            }
            else {
                #Double the backslashes in front of a quote, escape the quote, then double any trailing backslashes
                $Escaped = $Item -replace '(\\*)"', '$1$1\"'
                $Escaped = $Escaped -replace '(\\+)$', '$1$1'
                $QuotedArguments.Add('"{0}"' -f $Escaped)
            }

        }

    }

    end {
        $QuotedArguments -join ' '
    }

}
