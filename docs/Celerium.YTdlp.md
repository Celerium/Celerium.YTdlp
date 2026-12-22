---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c1294a6e-109c-4428-ada1-040d73477652
Module Name: Celerium.YTdlp
PlatyPS schema version: 2024-05-01
title: Celerium.YTdlp Module
parent: Home
---

# Celerium.YTdlp Module

## Description

This module provides a PowerShell wrapper for the yt-dlp open source audio/video downloader. It can install & update yt-dlp using winget, download videos & audio using the highest quality settings, and read video metadata.

## Celerium.YTdlp

### [ConvertTo-YTdlpArgumentList](site/Internal/ConvertTo-YTdlpArgumentList.md)

Converts Invoke-YTdlp parameters into yt-dlp command line arguments

### [ConvertTo-YTdlpArgumentString](site/Internal/ConvertTo-YTdlpArgumentString.md)

Converts an array of arguments into a single command line string

### [Get-YTdlpExecutable](site/Internal/Get-YTdlpExecutable.md)

Finds the yt-dlp executable

### [Get-YTdlpLatestRelease](site/Internal/Get-YTdlpLatestRelease.md)

Gets the latest stable yt-dlp release from GitHub

### [Get-YTdlpVersion](site/Install/Get-YTdlpVersion.md)

Compares the local yt-dlp version to the latest stable version

### [Get-YTdlpVideoInfo](site/Information/Get-YTdlpVideoInfo.md)

Gets the metadata of a video without downloading it

### [Install-YTdlp](site/Install/Install-YTdlp.md)

Installs yt-dlp using winget

### [Invoke-YTdlp](site/Download/Invoke-YTdlp.md)

Runs yt-dlp with PowerShell parameters

### [Invoke-YTdlpProcess](site/Internal/Invoke-YTdlpProcess.md)

Runs an executable & streams its output

### [Invoke-YTdlpWinget](site/Internal/Invoke-YTdlpWinget.md)

Runs the Windows Package Manager (winget)

### [Save-YTdlpAudio](site/Download/Save-YTdlpAudio.md)

Downloads a video as an audio file using the highest quality settings

### [Save-YTdlpVideo](site/Download/Save-YTdlpVideo.md)

Downloads a video using the highest quality settings

### [Update-YTdlp](site/Install/Update-YTdlp.md)

Updates yt-dlp to the latest stable version
