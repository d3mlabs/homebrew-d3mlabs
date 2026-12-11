# Global dev CLI: finds repo with dev.yml, runs commands with pretty CLI (Frame, in-process Ruby).
#
# This is the GENERIC tool, org-blank by design: dev's source hardcodes no
# org content, and this formula ships none either. Org identity enters
# through a deployment formula (config.yml into etc/dev/ plus a dependency
# on this formula) — see `dev.rb` in this tap for the d3mlabs deployment,
# and dev's README, "Org configuration & deployment", for the adopter
# recipe. Individuals without an org can install this directly and write
# ~/.config/dev/config.yml by hand.
class DevCore < Formula
  desc "Find repo with dev.yml and run declared commands"
  homepage "https://github.com/d3mlabs/dev"
  # The `dev-core` archive of dev's own GitHub release (dev#429): the
  # dev-core target's `files:` selection of dev's checkout, packaged by
  # `dev release`. `dev deploy brew` rewrites this url/sha256 pair and the
  # install region below on each release.
  url "https://github.com/d3mlabs/dev/releases/download/v0.9.38/dev-core-0.9.38.zip"
  sha256 "8a18afeb9321b2962fed96b9ef8d36bd35784a841fc0c85148368b4f8e6ff3b6"

  # What the tool runs on is dev's to say: on every deploy that moves this
  # formula, `dev deploy brew` rewrites what lies between the two markers
  # from the release's record of dev-core's runtime group (dev#917) —
  # dev's dependencies.rb, `group :runtime`. The lines inside are the last
  # hand-written ones; the first deploy after the markers replaces them.
  # Edit outside the markers only.
  # dev:deps
  # rendered by `dev deploy brew` from the dev-core release entry — hand edits are overwritten
  depends_on "d3mlabs/d3mlabs/ruby@4.0.6"
  depends_on "gh"
  depends_on "git"
  depends_on "shadowenv"

  on_macos do
    depends_on "colima"
    depends_on "docker"
    depends_on "docker-buildx"
  end

  on_linux do
    depends_on "unzip"
    depends_on "zip"
  end
  # dev:end

  # The gems the tool runs on, vendored as resources so brew fetches them
  # before its network-less build sandbox and the install region installs
  # them offline — a plain `gem install` would reach rubygems.org mid-build
  # and fail. Both are dependency-free, so no transitive resources are
  # needed. The blocks are dev's to say: on every deploy that moves this
  # formula, `dev deploy brew` rewrites what lies between the two markers
  # from the release's record of dev-core's runtime group — the gem rows of
  # dev's dependencies.rb, each at the version and sha256 its Gemfile.lock
  # holds (dev#942). The lines inside are the last hand-written ones; the
  # first deploy after dev#942 replaces them. Edit outside the markers only.
  # dev:resources
  # rendered by `dev deploy brew` from the dev-core release entry — hand edits are overwritten
  resource "cli-ui" do
    url "https://rubygems.org/downloads/cli-ui-2.7.0.gem"
    sha256 "e36147f2e8088796b996f0560f577bd1599f2b6aa3c374fe09fff59af5589c35"
  end

  resource "sorbet-runtime" do
    url "https://rubygems.org/downloads/sorbet-runtime-0.6.13749.gem"
    sha256 "0a40b6ea1532e1407a5b1c8ac831819f1aee3450db5e7b2e796fe2745a1ce8ee"
  end
  # dev:end

  def install
    # Vendor runtime gems into libexec, independent of the build machine's
    # gems. GEM_HOME/GEM_PATH are install-time only: at run time bin/dev
    # finds `libexec/specifications` beside itself and selects these gems
    # in-process (Gem.use_paths), so the installed command exports nothing —
    # a wrapper's GEM_HOME leaked into every child dev spawned (dev#180,
    # dev#274, dev#333).
    ENV["GEM_HOME"] = libexec
    ENV["GEM_PATH"] = libexec

    # Homebrew fetches resources during the unsandboxed fetch phase, so
    # reference the already-downloaded file here. Calling r.fetch inside
    # install would re-download under the sandbox and fail.
    resources.each do |r|
      system "gem", "install", r.cached_download,
             "--no-document", "--ignore-dependencies", "--install-dir", libexec
    end

    # The archive's install is dev's to say: `dev deploy brew` renders what
    # lies between the two markers from the release archive on every deploy
    # that moves this formula (dev#914) — the tree whole, then a symlink per
    # executable in the archive's bin/. Edit outside the markers only.
    # dev:install
    # rendered by `dev deploy brew` from the dev-core archive — hand edits are overwritten
    (libexec/"dev-core").install Dir["*"]
    (libexec/"dev-core/ruby").make_symlink formula_opt_bin("d3mlabs/d3mlabs/ruby@4.0.6")/"ruby"
    (libexec/"dev-core/carried-exports.json").write <<~'JSON'
      {
        "xcode": [
          {
            "integration": "brew",
            "name": "xcodes",
            "version": "2.2.1",
            "targets": [],
            "source": "homebrew/core@c1383eb2716acff40601f33aca54219f5c62cde7",
            "metadata": {
              "tap_commit": "c1383eb2716acff40601f33aca54219f5c62cde7",
              "format": "source",
              "platforms": {
                "arm64_golden_gate": {
                  "hash": "SHA256=d777effdc52421eb8a02fe7aafbb2d29d1c91fa48b5b3da3bc2235bf70a42ab1",
                  "link": "https://ghcr.io/v2/homebrew/core/xcodes/blobs/sha256:d777effdc52421eb8a02fe7aafbb2d29d1c91fa48b5b3da3bc2235bf70a42ab1"
                },
                "arm64_sequoia": {
                  "hash": "SHA256=03c72ff6484f60faf9b0108fd6de11fd40067d49c5a3a2ce1ba46bcd9c283612",
                  "link": "https://ghcr.io/v2/homebrew/core/xcodes/blobs/sha256:03c72ff6484f60faf9b0108fd6de11fd40067d49c5a3a2ce1ba46bcd9c283612"
                },
                "arm64_tahoe": {
                  "hash": "SHA256=782c02a9dc9ededdaf4e6a0ed4c26a9fd47fd10be6e4f049add8e3d502248444",
                  "link": "https://ghcr.io/v2/homebrew/core/xcodes/blobs/sha256:782c02a9dc9ededdaf4e6a0ed4c26a9fd47fd10be6e4f049add8e3d502248444"
                }
              },
              "environments": {
                "host": [
                  "darwin"
                ]
              }
            }
          }
        ],
        "wwise": [
          {
            "integration": "brew",
            "name": "wwise-cli",
            "coordinate": {
              "tap": "d3mlabs/d3mlabs"
            },
            "version": "0.2.4-d3m.1",
            "targets": [],
            "source": "d3mlabs/d3mlabs@e1548cb41aeeb2be26feacaafb258a20de0c4880",
            "metadata": {
              "tap": "d3mlabs/d3mlabs",
              "tap_commit": "e1548cb41aeeb2be26feacaafb258a20de0c4880",
              "format": "source"
            }
          }
        ]
      }
    JSON
    ENV["GEM_HOME"] = libexec
    ENV["GEM_PATH"] = libexec
    resources.each { |r| system formula_opt_bin("d3mlabs/d3mlabs/ruby@4.0.6")/"gem", "install", r.cached_download, "--no-document", "--ignore-dependencies", "--install-dir", libexec }
    bin.install_symlink libexec/"dev-core/bin/dev"
    # dev:end
  end

  def caveats
    <<~EOS
      This is the org-blank tool. To adopt an org's configuration, install
      that org's deployment formula instead (d3mlabs: `brew install
      d3mlabs/d3mlabs/dev`). As an individual, configure dev by writing
      ~/.config/dev/config.yml — see the README for the available keys.
    EOS
  end

  test do
    # Outside a project dev is still a working CLI: `version` answers, and
    # the bare invocation lists the commands available there (exit 0).
    assert_match version.to_s, shell_output("#{bin}/dev version")
    assert_match "outside a project", shell_output("#{bin}/dev 2>&1")

    # The installed dev runs on the Ruby this formula depends on — the tap's
    # pinned `ruby@X.Y.Z`, reached through the `libexec/dev-core/ruby`
    # pointer the install region writes and bin/dev execs — never a Ruby
    # that happens to be on PATH (dev#938, dev#939). The expected line is
    # read off the dependency, so a moved pin moves the probe with it.
    pinned = deps.map(&:to_formula).find { |f| f.name.start_with?("ruby@") }
    refute_nil pinned, "dev-core depends on no ruby@X.Y.Z"
    label, found, path = shell_output("#{bin}/dev version --ruby").strip.split(" ", 3)
    assert_equal ["ruby", pinned.version.to_s], [label, found]
    assert_equal (pinned.opt_bin/"ruby").realpath, Pathname(path).realpath
  end
end
