# homebrew-trackaudio

Homebrew tap for [TrackAudio](https://github.com/pierr3/TrackAudio), a next generation Audio-For-VATSIM ATC Client for macOS, Linux and Windows.

This repo is a Homebrew tap for an easier installation of TrackAudio, a multi-platform Audio client for VATSIM. The advantage of this is, that TrackAudio is easily upgraded using this mechanism.

## Usage

Add the tap by using the following command:

```
brew tap flymia/homebrew-trackaudio
```

Install the newly added cask:

```
brew install trackaudio
```
## Updates

The workflow `.github/workflows/update-cask.yml` runs daily and checks for a new TrackAudio release. If there is one, it updates the cask with `Tools/updateCask.sh`, runs `brew style`, `brew audit` and a test install, and then opens a pull request.

To update by hand, run `Tools/updateCask.sh` locally.
