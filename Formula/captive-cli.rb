class CaptiveCli < Formula
  desc "CLI développeur de la plateforme Captive"
  homepage "https://github.com/captive-studio/captive-platform"
  url "https://rubygems.org/gems/captive-cli-1.16.1.gem"
  sha256 "df02af7a14020ba559afa36c89804ec96052f5e3ba1378049e8ed671dd904ace"
  license "MIT"

  depends_on "kubernetes-cli"
  depends_on "ruby"

  # RubyGems 4.1 refuse une dépendance publiée depuis moins d'un jour (cooldown) : reactiv-cli,
  # publiée au même tag, s'installe d'abord depuis son fichier, qui n'y est pas soumis.
  resource "reactiv-cli" do
    url "https://rubygems.org/gems/reactiv-cli-1.16.1.gem"
    sha256 "8cb60598ffe519f587cb0af7e4f314142bbba516a6d02721968a89ad8e7d8c3a"
  end

  # Contrairement à captive-release, le gem a des dépendances (thor, tty-prompt…) : gem
  # install les résout dans libexec au lieu de --ignore-dependencies.
  def install
    ENV["GEM_HOME"] = libexec
    reactiv = resource("reactiv-cli")
    reactiv.fetch
    system "gem", "install", reactiv.cached_download, "--no-document", "--install-dir", libexec
    system "gem", "install", cached_download, "--no-document", "--install-dir", libexec
    # Version de transition : la gem captive-cli tire reactiv-cli, dont captive est l'alias déprécié
    # qui affiche le warning. La formule disparaît ensuite au profit de reactiv-cli (formula_renames.json).
    %w[reactiv captive].each do |cmd|
      (bin/cmd).write_env_script(libexec/"bin/#{cmd}", GEM_HOME: libexec, GEM_PATH: libexec)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/captive version")
  end
end
