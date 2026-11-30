class Kmshot < Formula
  desc "Menu-bar screenshot tool: select, wait 5s, capture, annotate, copy"
  homepage "https://github.com/sheikh-0/kmshot"
  url "https://github.com/sheikh-0/kmshot/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "f3486e97ed5542444b97fca3b2b5f3a12149bd53a82b7db38efa888098d0c32d"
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
      Undo with `kmshot-setup --undo`.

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
