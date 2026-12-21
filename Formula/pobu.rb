class Pobu < Formula
  desc "Spotlight-style launcher bar for macOS"
  homepage "https://github.com/AmaneKai/pobu"
  url "https://github.com/AmaneKai/pobu/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "c71d6d41eb23d9a27f55343cb7944c37d22697a25daf1d3e6eba0ada0e446967"
  license "MIT"

  depends_on macos: :sonoma

  def install
    system "swift", "build", "--configuration", "release", "--disable-sandbox"

    app = prefix/"Pobu.app/Contents"
    (app/"MacOS").mkpath
    (app/"Resources").mkpath
    cp "Bundle/Info.plist", app/"Info.plist"
    cp "Bundle/Pobu.icns", app/"Resources/Pobu.icns"
    cp ".build/release/pobu", app/"MacOS/pobu"
    system "codesign", "--force", "--sign", "-", "--identifier", "dev.pobu.app", prefix/"Pobu.app"

    bin.install_symlink app/"MacOS/pobu"
  end

  service do
    run [opt_prefix/"Pobu.app/Contents/MacOS/pobu"]
    keep_alive true
    log_path var/"log/pobu.log"
    error_log_path var/"log/pobu.log"
  end

  def caveats
    <<~EOS
      Start Pobu now and at every login:
        brew services start pobu

      The default hotkey is cmd+space, which Spotlight already uses. Turn Spotlight's
      shortcut off in System Settings > Keyboard > Keyboard Shortcuts > Spotlight, or
      add a line such as `hotkey opt+space` to ~/.config/pobu/config.

      Pobu needs no Accessibility permission.
    EOS
  end

  test do
    assert_predicate prefix/"Pobu.app/Contents/MacOS/pobu", :executable?
  end
end
