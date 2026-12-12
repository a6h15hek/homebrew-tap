cask "lyricwall" do
  version "1.2.0"
  sha256 "4cecb8b98e3040dc9b74f4e0550d964e04d12492feeafc83e9d45a54ae5859a0"

  url "https://github.com/a6h15hek/lyricwall/releases/download/v#{version}/LyricWall-#{version}-macOS.zip"
  name "LyricWall"
  desc "Synced lyrics rolling on your wallpaper, made for ultrawide monitors"
  homepage "https://github.com/a6h15hek/lyricwall"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "LyricWall.app"

  postflight_steps do
    # Not notarised yet: clear the quarantine flag so it opens without a Gatekeeper prompt.
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/LyricWall.app"], must_succeed: false
    # Start it now; on first launch it turns on "Open at login" itself.
    run "/usr/bin/open", args: ["{{appdir}}/LyricWall.app"], must_succeed: false
  end

  uninstall launchctl: "com.a6h15hek.lyricwall",
            quit:      "com.a6h15hek.lyricwall"

  zap trash: [
    "~/Library/Application Support/LyricWall",
    "~/Library/Caches/LyricWall",
    "~/Library/Preferences/com.a6h15hek.lyricwall.plist",
  ]

  caveats <<~EOS
    LyricWall runs in the menu bar (♪) and opens at login (toggle it in the ♪ menu).
    Play a song on YouTube in Chrome, Spotify or Apple Music and the lyrics roll on your wallpaper.
    The first time, allow it to control Google Chrome so it can use the left third of an ultrawide.
  EOS
end
