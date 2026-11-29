#Region     [ Import functions ]

#Every function is exposed by the module, the file name must match the function name
$FunctionFolders = 'Private', 'Public'
$FunctionFiles   = foreach ($Folder in $FunctionFolders) {
    Get-ChildItem -Path (Join-Path -Path $PSScriptRoot -ChildPath $Folder) -Filter '*.ps1' -File -Recurse -ErrorAction SilentlyContinue
}

foreach ($File in $FunctionFiles) {

    try {
        . $File.FullName
    }
    catch {
        Write-Error "Failed to import [ $($File.FullName) ] - $($_.Exception.Message)"
    }

}

Export-ModuleMember -Function $FunctionFiles.BaseName

#EndRegion  [ Import functions ]
