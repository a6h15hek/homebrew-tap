cask "lyricwall" do
  version "1.1.0"
  sha256 "5e65604274f7919d136f95783ac36f0952cf9cf544f283e15ce26f6b07ab236c"

  url "https://github.com/a6h15hek/lyricwall/releases/download/v#{version}/LyricWall-#{version}-macOS.zip"
  name "LyricWall"
  desc "Synced lyrics rolling on your wallpaper, made for ultrawide monitors"
  homepage "https://github.com/a6h15hek/lyricwall"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: ">= :ventura"

  app "LyricWall.app"

  postflight do
    # Not notarised yet: drop the quarantine flag so it opens without a Gatekeeper prompt.
    system_command "/usr/bin/xattr",
                   args:         ["-dr", "com.apple.quarantine", "#{appdir}/LyricWall.app"],
                   must_succeed: false

    # Start at login (and now).
    agents = File.expand_path("~/Library/LaunchAgents")
    FileUtils.mkdir_p agents
    plist = "#{agents}/com.a6h15hek.lyricwall.plist"
    File.write plist, <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
      <plist version="1.0">
      <dict>
          <key>Label</key><string>com.a6h15hek.lyricwall</string>
          <key>ProgramArguments</key><array><string>#{appdir}/LyricWall.app/Contents/MacOS/LyricWall</string></array>
          <key>RunAtLoad</key><true/>
          <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
          <key>ProcessType</key><string>Interactive</string>
      </dict>
      </plist>
    XML
    system_command "/bin/launchctl", args: ["bootout", "gui/#{Process.uid}/com.a6h15hek.lyricwall"], must_succeed: false
    system_command "/bin/launchctl", args: ["bootstrap", "gui/#{Process.uid}", plist], must_succeed: false
  end

  uninstall launchctl: "com.a6h15hek.lyricwall",
            quit:      "com.a6h15hek.lyricwall",
            delete:    "~/Library/LaunchAgents/com.a6h15hek.lyricwall.plist"

  zap trash: [
    "~/Library/Application Support/LyricWall",
    "~/Library/Caches/LyricWall",
  ]

  caveats <<~EOS
    LyricWall runs in the menu bar (♪) and starts at login.
    Play a song on YouTube in Chrome, Spotify or Apple Music and the lyrics roll on your wallpaper.
    The first time, allow it to control Google Chrome so it can use the left third of an ultrawide.
  EOS
end
