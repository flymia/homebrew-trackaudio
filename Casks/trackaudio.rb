cask "trackaudio" do
    arch arm: "apple-silicon", intel: "x64"
    version "1.4.0"

    on_arm do
      sha256 "e389f031ccf3dbdba847aa225efb70c52ed6a1e52ad36597fb705b237dfed35a"
    end

    on_intel do
      sha256 "9e903645ace6b771db380b47f42c9c3697db97b652821c2898ca4ff51e6f3650"
    end

    url "https://github.com/pierr3/TrackAudio/releases/download/#{version}/trackaudio-#{version}-#{arch}.dmg"
    name "TrackAudio"
    desc "A next generation Audio-For-VATSIM ATC Client for macOS, Linux and Windows."
    homepage "https://github.com/pierr3/TrackAudio"

    zap trash: [
      "~/Library/Application Support/TrackAudio"
    ]

    app "TrackAudio.app"
end
