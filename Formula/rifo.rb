class Rifo < Formula
  desc "Tiling window manager for macOS"
  homepage "https://github.com/AmaneKai/rifo"
  url "https://github.com/AmaneKai/rifo/archive/refs/tags/v0.0.2.tar.gz"
  sha256 "eef936a4857e97b30cae5a6b8d97c30b2e5ca8ab4aa36f61555142f4706c2e8c"
  license "MIT"

  depends_on macos: :tahoe

  def install
    system "swift", "build", "--configuration", "release", "--disable-sandbox"

    app = prefix/"Rifo.app/Contents"
    (app/"MacOS").mkpath
    (app/"Resources").mkpath
    cp "Bundle/Info.plist", app/"Info.plist"
    cp "Bundle/Rifo.icns", app/"Resources/Rifo.icns"
    cp ".build/release/rifo", app/"MacOS/rifo"
    system "codesign", "--force", "--sign", "-", "--identifier", "dev.rifo", prefix/"Rifo.app"

    bin.install_symlink app/"MacOS/rifo"
  end

  service do
    run [opt_prefix/"Rifo.app/Contents/MacOS/rifo"]
    keep_alive true
    log_path var/"log/rifo.log"
    error_log_path var/"log/rifo.log"
  end

  def caveats
    <<~EOS
      Rifo needs Accessibility permission. Open System Settings > Privacy & Security >
      Accessibility and enable #{opt_prefix}/Rifo.app.

      Start it now and at every login:
        brew services start rifo

      After each update, grant Accessibility again. The signature changes with each build.
    EOS
  end

  test do
    assert_predicate prefix/"Rifo.app/Contents/MacOS/rifo", :executable?
  end
end
