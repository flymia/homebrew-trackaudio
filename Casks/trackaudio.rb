cask "trackaudio" do
  arch arm: "apple-silicon", intel: "x64"

  version "1.4.0"
  sha256 arm:   "e389f031ccf3dbdba847aa225efb70c52ed6a1e52ad36597fb705b237dfed35a",
         intel: "9e903645ace6b771db380b47f42c9c3697db97b652821c2898ca4ff51e6f3650"

  url "https://github.com/pierr3/TrackAudio/releases/download/#{version}/trackaudio-#{version}-#{arch}.dmg"
  name "TrackAudio"
  desc "Next generation Audio-For-VATSIM ATC client"
  homepage "https://github.com/pierr3/TrackAudio"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :monterey

  app "TrackAudio.app"

  zap trash: "~/Library/Application Support/TrackAudio"
end
