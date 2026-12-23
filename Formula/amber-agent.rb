class AmberAgent < Formula
  desc "C++ AI agent harness: headless CLI, ncurses TUI, benchmark harness"
  homepage "https://github.com/jtrefon/amber"
  version "0.9.0"
  url "https://github.com/jtrefon/amber/releases/download/v#{version}/amber-#{version}-darwin-arm64.tar.gz"
  license "Apache-2.0"

  # Populated by the bump workflow from the release checksums (see
  # .github/workflows/bump.yml). Apple Silicon only: amber no longer ships
  # Intel macOS tarballs, so no on_intel block exists.
  on_arm do
    sha256 "7d0b02d8b92180643618a72806dd9c068d1226a2006a7939934989eb62e92ca2"
  end

  depends_on "ncurses"

  def install
    # Homebrew normally removes the single usr directory during extraction.
    root = Pathname("usr/local").directory? ? Pathname("usr/local") : Pathname("local")
    bin.install (root/"bin").children
    lib.install (root/"lib").children
    include.install root/"include/amber-agent"
    libexec.install root/"libexec/amber"
    share.install root/"share/amber", root/"share/amber-bench"
    (share/"doc/amber-agent").install (root/"share/doc/amber-agent").children
    man1.install (root/"share/man/man1").children
    Dir[lib/"pkgconfig/*.pc"].each do |pc|
      inreplace pc, "/usr/local", prefix.to_s
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/amber-cli --version")
    assert_path_exists include/"amber-agent/agent/agent.h"
    assert_path_exists share/"doc/amber-agent/THIRD_PARTY_LICENSES"
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end
end
