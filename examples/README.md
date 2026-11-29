# Automation & Samples

Examples of using the Celerium.YTdlp module. All the examples use `https://www.youtube.com/watch?v=cE0wfjsybIQ` as the default video & can be run with the `-Verbose` parameter to show progress.

| Example                                                  | Description                                                                                                  |
|----------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| [Invoke-VideoDownload.ps1](./Invoke-VideoDownload.ps1)   | Downloads a video with the highest settings (best video + best audio merged into a mkv with embedded metadata) |
| [Invoke-AudioDownload.ps1](./Invoke-AudioDownload.ps1)   | Downloads a video & converts it to a mp3 with the highest settings                                           |

The audio example is the PowerShell version of this yt-dlp command:

```posh
yt-dlp $Url -x --audio-format mp3 -N 12 -w -v --embed-metadata -o "%(title)s.%(ext)s"
```

```posh
Save-YTdlpAudio -Url $Url -AudioFormat mp3 -ConcurrentFragments 12 -NoOverwrites -Verbose
```

- :information_source: In yt-dlp `-n` is the `--netrc` option, the number of concurrent fragments is `-N`.
- :information_source: FFmpeg is required to merge streams & convert audio. `Install-YTdlp` installs yt-dlp, FFmpeg, & Deno using winget.

yt-dlp documentation:

- [yt-dlp usage and options](https://github.com/yt-dlp/yt-dlp#usage-and-options)
- [yt-dlp installation](https://github.com/yt-dlp/yt-dlp/wiki/Installation)
