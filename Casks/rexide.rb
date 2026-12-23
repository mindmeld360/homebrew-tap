cask "rexide" do
  version :latest
  sha256 :no_check

  url "https://github.com/mindmeld360/rex-releases/releases/download/latest/RexIDE-macOS.tgz"
  name "RexIDE"
  desc "AI coding terminal for running Claude Code, Codex, OpenCode, and Antigravity side by side"
  homepage "https://rex.mindmeld360.com"

  depends_on arch: :arm64

  installer script: {
    executable: "/bin/bash",
    args:       [
      "-c",
      <<~EOS,
        set -euo pipefail
        export JDEPLOY_HEADLESS=1
        launcher="$(find "#{staged_path}" -maxdepth 4 -path "*.app/Contents/MacOS/Client4JLauncher" | head -n 1)"
        if [[ -z "$launcher" ]]; then
          echo "Error: RexIDE installer launcher not found in #{staged_path}" >&2
          exit 1
        fi
        "$launcher" --jdeploy:update || true
        "$launcher" --jdeploy:command=install
      EOS
    ],
    sudo:       false,
  }

  uninstall delete: [
    "~/Applications/RexIDE.app",
    "/Applications/RexIDE.app",
  ]

  zap trash: [
    "~/.jdeploy/gh-packages-arm64/github.com/mindmeld360/rex-releases",
    "~/.jdeploy/manifests/arm64/d2b2744e70ee426e261a38b60fbb8fb8.rexide",
    "~/.rexide",
  ]

  caveats <<~EOS
    RexIDE installs into ~/Applications/RexIDE.app and updates automatically on launch.
    Launch it from Spotlight or run:
      open -a RexIDE
  EOS
end
