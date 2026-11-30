class Kmshot < Formula
  desc "Menu-bar screenshot tool: select, wait 5s, capture, annotate, copy"
  homepage "https://github.com/sheikh-0/kmshot"
  url "https://github.com/sheikh-0/kmshot/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "782ccc1c07bc6b30dd224277dd845e11bc83240a8ddcdf38d1d57a37d46c8d04"
  license "MIT"

  depends_on :macos

  on_macos do
    depends_on macos: :sonoma
  end

  def install
    system "./build.sh"
    prefix.install "build/KMshot.app"
  end

  service do
    run [opt_prefix/"KMshot.app/Contents/MacOS/KMshot", "--background"]
    run_type :immediate
    keep_alive false
  end

  def caveats
    <<~EOS
      Start KMshot now:
        open #{opt_prefix}/KMshot.app
      Optional, for Spotlight / Launchpad / Dock:
        ln -sfn #{opt_prefix}/KMshot.app ~/Applications/KMshot.app

      The first capture asks for Screen Recording permission. Grant it, then quit and
      relaunch KMshot. macOS asks again after each upgrade (ad-hoc signed build).
    EOS
  end

  test do
    app = prefix/"KMshot.app"
    assert_path_exists app/"Contents/MacOS/KMshot"
    assert_match "io.github.sheikh-0.kmshot", (app/"Contents/Info.plist").read
    system "codesign", "--verify", app
  end
end
