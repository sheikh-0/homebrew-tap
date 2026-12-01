class Kmshot < Formula
  desc "Menu-bar screenshot and screen-recording tool with annotations"
  homepage "https://github.com/sheikh-0/kmshot"
  url "https://github.com/sheikh-0/kmshot/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "2fb76d409c0cf239a2da08febe8ff6d6fd8135efebe8a2a926a81e785b67c4f0"
  license "MIT"

  depends_on :macos

  on_macos do
    depends_on macos: :sonoma
  end

  def install
    system "./build.sh"
    prefix.install "build/KMshot.app"
    bin.install "scripts/kmshot-setup"
  end

  service do
    run [opt_prefix/"KMshot.app/Contents/MacOS/KMshot", "--background"]
    run_type :immediate
    keep_alive false
  end

  def caveats
    <<~EOS
      Finish setup (link into ~/Applications, pin in the Dock, start at login):
        kmshot-setup
      Rerun it after `brew upgrade kmshot`. Undo with `kmshot-setup --undo`.

      The first capture asks for Screen Recording permission. Grant it, then quit and
      relaunch KMshot. macOS asks again after each upgrade (ad-hoc signed build).
    EOS
  end

  test do
    app = prefix/"KMshot.app"
    assert_path_exists app/"Contents/MacOS/KMshot"
    assert_match "io.github.sheikh-0.kmshot", (app/"Contents/Info.plist").read
    system "codesign", "--verify", app
    assert_match "kmshot-setup", shell_output("#{bin}/kmshot-setup --help")
  end
end
