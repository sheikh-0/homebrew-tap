class Kmshot < Formula
  desc "Menu-bar screenshot and screen-recording tool with annotations"
  homepage "https://github.com/sheikh-0/kmshot"
  url "https://github.com/sheikh-0/kmshot/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "50d78a4f247596970d53b6ff25375c6f321a1e948d21704e40ca97e03c71f18f"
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
