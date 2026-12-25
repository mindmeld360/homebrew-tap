cask "rexide" do
  version :latest
  sha256 :no_check

  url "https://github.com/mindmeld360/rex-releases/releases/download/latest/RexIDE-macOS.tgz"
  name "RexIDE"
  desc "AI coding terminal for Claude Code, Codex, OpenCode, Antigravity, and Pi"
  homepage "https://rex.mindmeld360.com"

  depends_on arch: :arm64

  installer script: {
    executable: "/bin/bash",
    args:       [
      "-c",
      <<~EOS,
        set -euo pipefail
        launcher="$(find "#{staged_path}" -maxdepth 4 -path "*.app/Contents/MacOS/Client4JLauncher" | head -n 1)"
        if [[ -z "$launcher" ]]; then
          echo "Error: RexIDE installer launcher not found in #{staged_path}" >&2
          exit 1
        fi
        JDEPLOY_HEADLESS=1 "$launcher" --jdeploy:update || true
        JDEPLOY_HEADLESS=1 "$launcher" --jdeploy:command=install
        app_path="$HOME/Applications/RexIDE.app"
        if [[ -d "$app_path" ]]; then
          /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app_path" >/dev/null 2>&1 || true
          if [[ -z "${CI:-}" && -z "${SSH_CONNECTION:-}" ]]; then
            unset JDEPLOY_HEADLESS
            open "$app_path" || true
          fi
        fi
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
    RexIDE installs into ~/Applications/RexIDE.app, launches automatically on desktop installs, and updates automatically on launch.
    Press Cmd+/ or click the keyboard icon in the status bar to see shortcuts, slash commands, and skills.
    You can also launch it anytime from Spotlight or:
      open -a RexIDE
  EOS
end
