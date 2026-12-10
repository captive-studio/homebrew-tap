class ReactivCli < Formula
  desc "CLI développeur de la plateforme Reactiv"
  homepage "https://github.com/captive-studio/captive-platform"
  # url et sha256 réécrits par le workflow release-reactiv-cli.yml de captive-platform à chaque tag.
  url "https://rubygems.org/gems/reactiv-cli-1.16.0.gem"
  sha256 "c5a5068636f0c64ae36c6d9885e624f468ab7e6251e9aa593842c94bd48b1100"
  license "MIT"

  depends_on "kubernetes-cli"
  depends_on "ruby"

  # Contrairement à captive-release, le gem a des dépendances (thor, tty-prompt…) : gem
  # install les résout dans libexec au lieu de --ignore-dependencies.
  def install
    ENV["GEM_HOME"] = libexec
    system "gem", "install", cached_download, "--no-document", "--install-dir", libexec
    # captive : alias déprécié de reactiv (ADR 0065 de captive-platform), retiré à la mineure suivante.
    %w[reactiv captive].each do |cmd|
      (bin/cmd).write_env_script(libexec/"bin/#{cmd}", GEM_HOME: libexec, GEM_PATH: libexec)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/reactiv version")
  end
end
