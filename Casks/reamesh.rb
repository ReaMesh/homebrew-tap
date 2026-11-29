cask "reamesh" do
  version "1.3.0"
  sha256 "dd26a0e14cddf0f25a150e02d2fba78693561c95aaf53c13b7e9f774666a8446"

  url "https://github.com/ReaMesh/ReaMesh/releases/download/v#{version}/ReaMesh_#{version}.dmg",
      verified: "github.com/ReaMesh/ReaMesh/"
  name "ReaMesh"
  desc "Peer-to-peer real-time collaboration for REAPER"
  homepage "https://reamesh.com/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # The app updates itself (Tauri updater) and installs the REAPER extension
  # on first launch, so the cask only ships the app.
  auto_updates true
  depends_on macos: ">= :big_sur"

  app "ReaMesh.app"

  # ReaMesh is signed ad-hoc, not notarized. Without this, Gatekeeper blocks
  # the first launch and asks for "Open Anyway" in System Settings. Clearing
  # the flag on the whole bundle also keeps it off the extension the app
  # copies into REAPER's UserPlugins folder.
  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/ReaMesh.app"]
  end

  uninstall quit: "com.reamesh.ReaMesh"

  zap trash: [
    "~/Library/Application Support/com.reamesh.ReaMesh",
    "~/Library/Application Support/REAPER/UserPlugins/reaper_reamesh.dylib",
    "~/Library/Caches/com.reamesh.ReaMesh",
    "~/Library/Logs/com.reamesh.ReaMesh",
    "~/Library/Preferences/com.reamesh.ReaMesh.plist",
    "~/Library/Saved Application State/com.reamesh.ReaMesh.savedState",
    "~/Library/WebKit/com.reamesh.ReaMesh",
  ]
end
