# typed: false
# frozen_string_literal: true

# bin/update-formula rewrites the url, the sha256 and the resources; the rest is by hand.
class DotAgent < Formula
  desc "Build your coding agents, skills and plugins from your private profile repo"
  homepage "https://dota.gent"
  url "https://rubygems.org/downloads/dot-agent-1.2.0.gem"
  sha256 "857f63632790d20169624c3c5b24d0310bf6f1cc60ed0da0dd42fbc6f1ea2d36"
  license "MIT"

  # git is left out: Homebrew always has it, and `brew audit --new` rejects it.
  # rugged, which makes dota read repositories without starting git each time,
  # is compiled with these.
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "gh"
  # Ruby 4: the gem needs 4.0 or newer, which `gem install` enforces, and
  # `ruby` is 4.x. Not the alias `ruby@4`, which `brew linkage --test` rejects.
  depends_on "ruby"

  # Used by the skills the gem ships, not by dota itself. pr-review-cycle needs
  # bash 4.4 or newer, and macOS has 3.2.
  depends_on "bash" => :recommended
  depends_on "jq" => :recommended
  depends_on "just" => :recommended

  uses_from_macos "curl"
  uses_from_macos "less"

  # rugged links these; macOS has its own.
  on_linux do
    depends_on "openssl@4"
    depends_on "zlib-ng-compat"
  end

  # The runtime dependencies of dot-agent.gemspec, and theirs, and rugged, pinned
  # to the versions in the Gemfile.lock of the release.
  resource "addressable" do
    url "https://rubygems.org/downloads/addressable-2.10.0.gem"
    sha256 "5e13b9c001adf01dd65ad6e0d2a91d2bc07885c0ff2b83f48cbcd95e08d9de62"
  end

  resource "afm" do
    url "https://rubygems.org/downloads/afm-1.0.1.gem"
    sha256 "4fc98c6ea9cad60c25ae12bad517513b0d6fdbedc099e25be88bf47977b7d879"
  end

  resource "Ascii85" do
    url "https://rubygems.org/downloads/Ascii85-3.0.0.gem"
    sha256 "84b4fe7bf61e0ca1e24e03fac3fa3663c6e18bb96576d1101c0d27712f96925d"
  end

  resource "asciidoctor" do
    url "https://rubygems.org/downloads/asciidoctor-2.0.26.gem"
    sha256 "16e3accf1fc206bbd6335848649d7fd65f31d2daa60d85af13d47a8ee4b071c1"
  end

  resource "asciidoctor-pdf" do
    url "https://rubygems.org/downloads/asciidoctor-pdf-2.3.28.gem"
    sha256 "bda933fc79b484988f5e90aeb376283a08487ea4d2a532a53024098c4f56fb21"
  end

  resource "asciidown" do
    url "https://rubygems.org/downloads/asciidown-0.1.0.gem"
    sha256 "3634e970f83d6150906b7a60129a443e446ccec4e38d9167aa9feee9147afd1f"
  end

  resource "bigdecimal" do
    url "https://rubygems.org/downloads/bigdecimal-4.1.4.gem"
    sha256 "786b23cdc1f7d300c68400d618781cf8c812a5eceb657e7792774569a8cae593"
  end

  resource "binding_of_caller" do
    url "https://rubygems.org/downloads/binding_of_caller-2.0.0.gem"
    sha256 "e53eebf8428a85587aede7b43a83e7419eb85b8b690938a96aa330d03052d517"
  end

  resource "concurrent-ruby" do
    url "https://rubygems.org/downloads/concurrent-ruby-1.3.8.gem"
    sha256 "b2f1be836e968ccc78ccfce277ea79c72a88633f22306782c16ff23fb415d1e1"
  end

  resource "css_parser" do
    url "https://rubygems.org/downloads/css_parser-1.22.0.gem"
    sha256 "f274988a40c6178305530d60e7deb5162f7b5538b701b61b5488fc703e5b40c1"
  end

  resource "csv" do
    url "https://rubygems.org/downloads/csv-3.3.8.gem"
    sha256 "1cac2923c8aace44c53f43953ab4ba38f347f4edccccec31c1e6036c09bf8a07"
  end

  resource "debug_inspector" do
    url "https://rubygems.org/downloads/debug_inspector-1.2.0.gem"
    sha256 "9bdfa02eebc3da163833e6a89b154084232f5766087e59573b70521c77ea68a2"
  end

  resource "dry-cli" do
    url "https://rubygems.org/downloads/dry-cli-1.4.1.gem"
    sha256 "b8015bb76c708aa8705a36faf694973e75eeeffca39b89c8e172dc6f66a7d874"
  end

  resource "dry-cli-autocomplete" do
    url "https://rubygems.org/downloads/dry-cli-autocomplete-0.6.0.gem"
    sha256 "4a8b904cc802168ad1657a941cdf8dbec1915b4c825a35eb049fb0ac037947ca"
  end

  resource "dry-cli-help" do
    url "https://rubygems.org/downloads/dry-cli-help-0.6.0.gem"
    sha256 "10def4049bdae8c19e7412f3cefc062829048dbfa3a42155788b333c381766c9"
  end

  resource "dry-cli-ui" do
    url "https://rubygems.org/downloads/dry-cli-ui-0.7.0.gem"
    sha256 "2efc8570a0dbe8c0c6e31f2767ce18ca14d7ca639301206ef100adc69282c51d"
  end

  resource "dry-inflector" do
    url "https://rubygems.org/downloads/dry-inflector-1.3.1.gem"
    sha256 "7fb0c2bb04f67638f25c52e7ba39ab435d922a3a5c3cd196120f63accb682dcc"
  end

  resource "hana" do
    url "https://rubygems.org/downloads/hana-1.3.7.gem"
    sha256 "5425db42d651fea08859811c29d20446f16af196308162894db208cac5ce9b0d"
  end

  resource "hashery" do
    url "https://rubygems.org/downloads/hashery-2.2.2.gem"
    sha256 "786b64d98ecb889caa854c7dc916ee016a87c817a7af0dd8d0df66bb585f19e5"
  end

  resource "inquirex" do
    url "https://rubygems.org/downloads/inquirex-0.12.1.gem"
    sha256 "ec9bda0f2de064935144c4ec258c81b939c6883dfbe3a58ef6a6568c909b075e"
  end

  resource "json_schemer" do
    url "https://rubygems.org/downloads/json_schemer-2.5.0.gem"
    sha256 "2f01fb4cce721a4e08dd068fc2030cffd0702a7f333f1ea2be6e8991f00ae396"
  end

  resource "kramdown" do
    url "https://rubygems.org/downloads/kramdown-2.6.1.gem"
    sha256 "fbef3479b69c875aacb118dde77a40d6cc3a91e2c1d505a4c3f3f9e92d142641"
  end

  resource "logger" do
    url "https://rubygems.org/downloads/logger-1.7.0.gem"
    sha256 "196edec7cc44b66cfb40f9755ce11b392f21f7967696af15d274dde7edff0203"
  end

  resource "matrix" do
    url "https://rubygems.org/downloads/matrix-0.4.3.gem"
    sha256 "a0d5ab7ddcc1973ff690ab361b67f359acbb16958d1dc072b8b956a286564c5b"
  end

  resource "ostruct" do
    url "https://rubygems.org/downloads/ostruct-0.6.3.gem"
    sha256 "95a2ed4a4bd1d190784e666b47b2d3f078e4a9efda2fccf18f84ddc6538ed912"
  end

  resource "pastel" do
    url "https://rubygems.org/downloads/pastel-0.8.0.gem"
    sha256 "481da9fb7d2f6e6b1a08faf11fa10363172dc40fd47848f096ae21209f805a75"
  end

  resource "pdf-core" do
    url "https://rubygems.org/downloads/pdf-core-0.9.0.gem"
    sha256 "4f368b2f12b57ec979872d4bf4bd1a67e8648e0c81ab89801431d2fc89f4e0bb"
  end

  resource "pdf-reader" do
    url "https://rubygems.org/downloads/pdf-reader-2.17.0.gem"
    sha256 "c11077c58e9b8ec198e35b455b159e9ecdd5e5820dcfd602d6759dc5632e1019"
  end

  resource "polyglot" do
    url "https://rubygems.org/downloads/polyglot-0.3.5.gem"
    sha256 "59d66ef5e3c166431c39cb8b7c1d02af419051352f27912f6a43981b3def16af"
  end

  resource "prawn" do
    url "https://rubygems.org/downloads/prawn-2.4.0.gem"
    sha256 "82062744f7126c2d77501da253a154271790254dfa8c309b8e52e79bc5de2abd"
  end

  resource "prawn-icon" do
    url "https://rubygems.org/downloads/prawn-icon-3.0.0.gem"
    sha256 "dac8d481dee0f60a769c0cab0fd1baec7351b4806bf9ba959cd6c65f6694b6f5"
  end

  resource "prawn-svg" do
    url "https://rubygems.org/downloads/prawn-svg-0.34.2.gem"
    sha256 "afff79d332940f6d59604d0b2810f54d46e9335533a2aa4e892fb7d514777a90"
  end

  resource "prawn-table" do
    url "https://rubygems.org/downloads/prawn-table-0.2.2.gem"
    sha256 "336d46e39e003f77bf973337a958af6a68300b941c85cb22288872dc2b36addb"
  end

  resource "prawn-templates" do
    url "https://rubygems.org/downloads/prawn-templates-0.1.2.gem"
    sha256 "117aa03db570147cb86fcd7de4fd896994f702eada1d699848a9529a87cd31f1"
  end

  resource "prism" do
    url "https://rubygems.org/downloads/prism-1.9.0.gem"
    sha256 "7b530c6a9f92c24300014919c9dcbc055bf4cdf51ec30aed099b06cd6674ef85"
  end

  resource "public_suffix" do
    url "https://rubygems.org/downloads/public_suffix-7.1.0.gem"
    sha256 "065ce917c650e71ed3b79f29f950cc64bcec8bf360baf664e0d850a8f3d79db9"
  end

  resource "regexp_parser" do
    url "https://rubygems.org/downloads/regexp_parser-2.13.4.gem"
    sha256 "1d0547814f57e6f00946957bd0ca201bc42f42cfb08eee89df60998aedcd8a3b"
  end

  resource "rexml" do
    url "https://rubygems.org/downloads/rexml-3.5.2.gem"
    sha256 "29fd9a1f0562a45eb9c4244d814731bac8371e587d22bf4a10ba472222640d0a"
  end

  resource "rouge" do
    url "https://rubygems.org/downloads/rouge-4.7.0.gem"
    sha256 "dba5896715c0325c362e895460a6d350803dbf6427454f49a47500f3193ea739"
  end

  resource "rugged" do
    url "https://rubygems.org/downloads/rugged-1.9.8.gem"
    sha256 "35cc71d1d93cef0e58fd49557ab592c8e0d9b33b835e589165a5fc5ea3654a4d"
  end

  resource "semantic_logger" do
    url "https://rubygems.org/downloads/semantic_logger-5.4.0.gem"
    sha256 "93039395bee1b7c39fccaf0290084a4293cb1fea174ca0b41c5c2cc3d0af1a29"
  end

  resource "simpleidn" do
    url "https://rubygems.org/downloads/simpleidn-0.3.0.gem"
    sha256 "12ca730bed2f3db04d11e9bfd1bca3e11fb37f55b21eb2e9793fb5814bf54d03"
  end

  resource "strings" do
    url "https://rubygems.org/downloads/strings-0.2.1.gem"
    sha256 "933293b3c95cf85b81eb44b3cf673e3087661ba739bbadfeadf442083158d6fb"
  end

  resource "strings-ansi" do
    url "https://rubygems.org/downloads/strings-ansi-0.2.0.gem"
    sha256 "90262d760ea4a94cc2ae8d58205277a343409c288cbe7c29416b1826bd511c88"
  end

  resource "treetop" do
    url "https://rubygems.org/downloads/treetop-1.6.18.gem"
    sha256 "a3043f32f1c652aa2abdf3a3848edb2d2f69897257af2675516ac61355c183da"
  end

  resource "ttfunk" do
    url "https://rubygems.org/downloads/ttfunk-1.7.0.gem"
    sha256 "2370ba484b1891c70bdcafd3448cfd82a32dd794802d81d720a64c15d3ef2a96"
  end

  resource "tty-box" do
    url "https://rubygems.org/downloads/tty-box-0.7.0.gem"
    sha256 "17f453a0c1df43871fdb6de461ee797b78574dacc652372fa2ae98a00785df8b"
  end

  resource "tty-color" do
    url "https://rubygems.org/downloads/tty-color-0.6.0.gem"
    sha256 "6f9c37ca3a4e2367fb2e6d09722762647d6f455c111f05b59f35730eeb24332a"
  end

  resource "tty-cursor" do
    url "https://rubygems.org/downloads/tty-cursor-0.7.1.gem"
    sha256 "79534185e6a777888d88628b14b6a1fdf5154a603f285f80b1753e1908e0bf48"
  end

  resource "tty-markdown" do
    url "https://rubygems.org/downloads/tty-markdown-0.7.2.gem"
    sha256 "1ed81db97028d006ba81e2cfd9fe0a04b0eb28650ad0d4086ed6e5627f4ac511"
  end

  resource "tty-progressbar" do
    url "https://rubygems.org/downloads/tty-progressbar-0.18.3.gem"
    sha256 "6cbb4260e55e74a9180d502143eb6a467d2c8e51bf5f3c9509fb5cacc3d4a5f6"
  end

  resource "tty-prompt" do
    url "https://rubygems.org/downloads/tty-prompt-0.23.1.gem"
    sha256 "fcdbce905238993f27eecfdf67597a636bc839d92192f6a0eef22b8166449ec8"
  end

  resource "tty-reader" do
    url "https://rubygems.org/downloads/tty-reader-0.9.0.gem"
    sha256 "c62972c985c0b1566f0e56743b6a7882f979d3dc32ff491ed490a076f899c2b1"
  end

  resource "tty-screen" do
    url "https://rubygems.org/downloads/tty-screen-0.8.2.gem"
    sha256 "c090652115beae764336c28802d633f204fb84da93c6a968aa5d8e319e819b50"
  end

  resource "tty-spinner" do
    url "https://rubygems.org/downloads/tty-spinner-0.9.3.gem"
    sha256 "0e036f047b4ffb61f2aa45f5a770ec00b4d04130531558a94bfc5b192b570542"
  end

  resource "tty-table" do
    url "https://rubygems.org/downloads/tty-table-0.12.0.gem"
    sha256 "fdc27a4750835c1a16efe19a0b857e3ced3652cc7aceafe6dca94908965b9939"
  end

  resource "unicode-display_width" do
    url "https://rubygems.org/downloads/unicode-display_width-2.6.0.gem"
    sha256 "12279874bba6d5e4d2728cef814b19197dbb10d7a7837a869bab65da943b7f5a"
  end

  resource "unicode_utils" do
    url "https://rubygems.org/downloads/unicode_utils-1.4.0.gem"
    sha256 "b922d0cf2313b6b7136ada6645ce7154ffc86418ca07d53b058efe9eb72f2a40"
  end

  resource "wisper" do
    url "https://rubygems.org/downloads/wisper-2.0.1.gem"
    sha256 "ce17bc5c3a166f241a2e6613848b025c8146fce2defba505920c1d1f3f88fae6"
  end

  resource "zeitwerk" do
    url "https://rubygems.org/downloads/zeitwerk-2.8.3.gem"
    sha256 "2c85125a8467ce069e20123d1e709a08955c9d29c118c25b46b7b7fafdbb92e5"
  end

  def install
    ENV["GEM_HOME"] = libexec

    resources.each do |dependency|
      system "gem", "install", dependency.cached_download, "--no-document", "--ignore-dependencies"
    end

    system "gem", "install", cached_download, "--no-document", "--ignore-dependencies"

    # What rugged was built in names Homebrew's compiler shims; only the
    # compiled library it left in the gem is needed.
    rm_r libexec.glob("gems/rugged-*/vendor/libgit2/build")

    # Not write_env_script: `dota install` runs the installers a profile lists,
    # `gem install` among them, and an exported GEM_HOME would send those gems
    # into this keg. The gem path is set inside the process instead.
    %w[dota pr-review-labels].each do |program|
      (bin/program).write <<~RUBY
        #!#{formula_opt_bin("ruby")}/ruby
        # frozen_string_literal: true

        Gem.paths = { "GEM_HOME" => "#{libexec}", "GEM_PATH" => "#{libexec}" }
        load "#{libexec}/bin/#{program}"
      RUBY
      chmod 0755, bin/program
    end

    generate_completions_from_executable(bin/"dota", "completion", shells: [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dota version")
    assert_match "complete -F _dota_completions dota", shell_output("#{bin}/dota completion bash")
    assert_match "verdict approved", shell_output("#{bin}/pr-review-labels --help")

    # rugged was built, so dota has no reason to install it.
    system formula_opt_bin("ruby")/"ruby", "-e",
           "Gem.paths = { 'GEM_HOME' => '#{libexec}', 'GEM_PATH' => '#{libexec}' }; " \
           "gem 'rugged', '~> 1.9'; require 'rugged'"

    # The document gems load only here.
    system bin/"dota", "concept", "explain", "--pdf", "--output", testpath/"dota.pdf"
    assert_equal "%PDF", (testpath/"dota.pdf").binread(4)

    # An installer sees the user's gem environment, not this keg's.
    profile = testpath/"profile"
    (profile/"config").mkpath
    (profile/".dot-agent.yml").write <<~YAML
      schema_version: 1
      type: personal-profile
    YAML
    (profile/"config/configuration.yml").write <<~YAML
      agents:
        - name: probe
          exists: test -f #{testpath}/gem-env
          installer: echo "$GEM_HOME $GEM_PATH" > #{testpath}/gem-env
    YAML
    system bin/"dota", "config", "validate", "--profile", profile
    with_env(GEM_HOME: "/user/home", GEM_PATH: "/user/path") do
      system bin/"dota", "agents", "install", "--profile", profile
    end
    assert_equal "/user/home /user/path\n", (testpath/"gem-env").read
  end
end
