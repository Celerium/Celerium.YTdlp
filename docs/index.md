---
external help file: Celerium.YTdlp-help.xml
Module Name: Celerium.YTdlp
online version: https://github.com/Celerium/Celerium.YTdlp
schema: 2.0.0
title: Home
has_children: true
layout: default
nav_order: 1
---
<h1 align="center">
  <br>
  <a href="https://github.com/yt-dlp/yt-dlp"><img src="https://raw.githubusercontent.com/Celerium/Celerium.YTdlp/refs/heads/main/.github/images/PoSHGallery_Celerium.YTdlp.png" alt="Celerium.YTdlp" width="200"></a>
  <br>
  Celerium.YTdlp
  <br>
</h1>

[![GitHub_Test][GitHub_Test-shield]][GitHub_Test-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://github.com/yt-dlp/yt-dlp">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.YTdlp/refs/heads/main/.github/images/PoSHGitHub_Celerium.YTdlp.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.YTdlp" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.YTdlp/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.YTdlp/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Thanks

Big thanks to the [yt-dlp](https://github.com/yt-dlp/yt-dlp) maintainers & contributors for the incredible open source audio/video downloader this module wraps.

## About The Project

The [Celerium.YTdlp](https://www.powershellgallery.com/packages/Celerium.YTdlp) PowerShell wrapper offers a convenient & consistent way of using [yt-dlp](https://github.com/yt-dlp/yt-dlp) from PowerShell. It can install & update yt-dlp, download videos or audio using the highest quality settings, & read video metadata as PowerShell objects.

- :book: **Celerium.YTdlp** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.YTdlp/)
- :book: yt-dlp's documentation can be found [here](https://github.com/yt-dlp/yt-dlp#usage-and-options)

Highlights:

- yt-dlp is installed with [winget](https://learn.microsoft.com/en-us/windows/package-manager/winget/) (`yt-dlp.yt-dlp`) which also installs the FFmpeg & Deno dependencies
- Compare the installed yt-dlp version to the latest **stable** release & update it
- Highest quality video & audio downloads with a single command
- Every parameter is PascalCase & the most common yt-dlp options are exposed, anything else can be passed with `-AdditionalArguments`
- Supports Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS

```posh
Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'
Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ'
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.YTdlp) with the following command:

```posh
Install-Module -Name Celerium.YTdlp
```

- :information_source: This module supports Windows PowerShell 5.1 & PowerShell 7+ on Windows, Linux, & macOS.
- :information_source: If you are running an older version of PowerShell, or if PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.YTdlp* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.YTdlp** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.YTdlp/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.YTdlp`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Save-YTdlpVideo
Get-Help Save-YTdlpVideo -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

yt-dlp must be installed. On Windows the module installs it with winget:

```posh
Import-Module Celerium.YTdlp

Install-YTdlp           # winget install yt-dlp.yt-dlp (also installs FFmpeg & Deno)
Get-YTdlpVersion        # Installed version vs the latest stable version
Update-YTdlp            # Updates yt-dlp only when a newer stable version exists
```

- :information_source: FFmpeg is required to merge video & audio streams, convert audio, & embed metadata. The winget package installs it for you.
- :information_source: winget is only available on Windows. On Linux & macOS install yt-dlp with your package manager (for example `brew install yt-dlp`) or the [standalone binary](https://github.com/yt-dlp/yt-dlp/wiki/Installation), `Update-YTdlp` will then use `yt-dlp --update-to stable`.
- :information_source: The module finds yt-dlp using the PATH & the default winget locations, a custom location can be used with the `-ExecutablePath` parameter.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

- The following is a table of functions:
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.YTdlp/tree/main/examples) folder of this repository.

|Category   |Function            |Description                                                           |Example              |
|-----------|--------------------|----------------------------------------------------------------------|---------------------|
|Install    |Install-YTdlp       |Installs yt-dlp using winget                                          |N/A                  |
|Install    |Get-YTdlpVersion    |Compares the local yt-dlp version to the latest stable version        |N/A                  |
|Install    |Update-YTdlp        |Updates yt-dlp to the latest stable version                           |N/A                  |
|Download   |Save-YTdlpVideo     |Downloads a video using the highest quality settings                  |Invoke-VideoDownload |
|Download   |Save-YTdlpAudio     |Downloads a video as an audio file using the highest quality settings |Invoke-AudioDownload |
|Download   |Invoke-YTdlp        |Core wrapper exposing the common yt-dlp options as parameters         |N/A                  |
|Information|Get-YTdlpVideoInfo  |Gets video metadata without downloading                               |N/A                  |

All functions, including the private helper functions, are exposed by the module.

### Download a video with the highest settings

```posh
Save-YTdlpVideo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Videos'
```

Uses `bestvideo*+bestaudio/best`, sorts by resolution, frame rate, HDR, & codec, merges to mkv, & embeds the metadata, chapters, & thumbnail.

### Download a video & convert it to a mp3 with the highest settings

```posh
Save-YTdlpAudio -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ' -OutputPath 'C:\Music'
```

### Use any yt-dlp option

```posh
# yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s"
Invoke-YTdlp -Url $Url -ExtractAudio -AudioFormat mp3 -ConcurrentFragments 12 -NoOverwrites -EmbedMetadata -OutputTemplate '%(title)s.%(ext)s' -Verbose

# Options without a parameter
Invoke-YTdlp -Url $Url -AdditionalArguments '--sponsorblock-remove', 'sponsor'
```

- :information_source: In yt-dlp `-n` is the `--netrc` option, the number of concurrent fragments is `-N`.
- :information_source: Add `-WhatIf` to any download function to see the yt-dlp command line without running it, `-Verbose` adds the yt-dlp `--verbose` option, & `-InformationAction SilentlyContinue` hides the yt-dlp progress.

### Read video metadata

```posh
(Get-YTdlpVideoInfo -Url 'https://www.youtube.com/watch?v=cE0wfjsybIQ').formats | Select-Object format_id, resolution, vcodec, acodec
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.YTdlp/blob/master/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.YTdlp/blob/master/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[GitHub_Test-shield]:               https://img.shields.io/github/actions/workflow/status/celerium/Celerium.YTdlp/test.yml?style=for-the-badge&label=Tests
[GitHub_Test-url]:                  https://github.com/Celerium/Celerium.YTdlp/actions/workflows/test.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.YTdlp/docs.yml?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.YTdlp/actions/workflows/docs.yml

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.YTdlp?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.YTdlp/blob/master/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.YTdlp?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.YTdlp

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.YTdlp?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.YTdlp

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.YTdlp?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.YTdlp

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.YTdlp?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.YTdlp

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.YTdlp?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.YTdlp/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.YTdlp?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.YTdlp/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.YTdlp?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.YTdlp/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.YTdlp?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.YTdlp/issues
