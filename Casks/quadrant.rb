cask "quadrant" do
  version "1.0.0-beta.2"
  sha256 "ab19a0ca4a6654dd7aba0ced61c5fb785d522c714674bf238bdc90d25de1652f"

  url "https://github.com/barrynauta/quadrant/releases/download/v#{version}/Quadrant-#{version}.zip"
  name "Quadrant"
  desc "Menu bar day planner and Eisenhower matrix with tasks in plain markdown"
  homepage "https://github.com/barrynauta/quadrant"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "Quadrant.app"
  binary "#{appdir}/Quadrant.app/Contents/Helpers/focus"

  # Quadrant is not notarized: without this, macOS blocks the first start.
  postflight_steps do
    run "/usr/bin/xattr",
        args: ["-dr", "com.apple.quarantine", "{{appdir}}/Quadrant.app"]
  end

  # Application Support/Quadrant also holds the Boards folder, the day plan and
  # the settings: zap leaves those and removes only the cache, logs and defaults.
  zap trash: [
    "~/Library/Application Support/Quadrant/cache",
    "~/Library/Application Support/Quadrant/log",
    "~/Library/Preferences/be.nauta.quadrant.plist",
  ]
end
