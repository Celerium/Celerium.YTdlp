---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions should be added to the tracking CSV when publishing an updated module or documentation version.

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below.

[Tracking CSV](https://github.com/Celerium/Celerium.YTdlp/blob/master/docs/functions.csv)

---

## CSV markdown table

|Category|Function|Example|Complete|Notes|
|--------|--------|-------|--------|-----|
|Install|Install-YTdlp|N/A|Yes|Installs yt-dlp (and the FFmpeg & Deno dependencies) using winget|
|Install|Update-YTdlp|N/A|Yes|Updates yt-dlp to the latest stable version|
|Install|Get-YTdlpVersion|N/A|Yes|Compares the local yt-dlp version to the latest stable version|
|Download|Invoke-YTdlp|N/A|Yes|Core wrapper that exposes the common yt-dlp options as parameters|
|Download|Save-YTdlpVideo|Invoke-VideoDownload|Yes|Downloads a video using the highest quality settings|
|Download|Save-YTdlpAudio|Invoke-AudioDownload|Yes|Downloads a video as an audio file using the highest quality settings|
|Information|Get-YTdlpVideoInfo|N/A|Yes|Gets video metadata without downloading|
|Internal|ConvertTo-YTdlpArgumentList|N/A|Yes|Converts Invoke-YTdlp parameters into yt-dlp arguments|
|Internal|ConvertTo-YTdlpArgumentString|N/A|Yes|Quotes & joins arguments into a command line string|
|Internal|Get-YTdlpExecutable|N/A|Yes|Finds the yt-dlp executable|
|Internal|Get-YTdlpLatestRelease|N/A|Yes|Gets the latest stable yt-dlp release from GitHub|
|Internal|Invoke-YTdlpProcess|N/A|Yes|Runs an executable & streams its output|
|Internal|Invoke-YTdlpWinget|N/A|Yes|Runs winget|
