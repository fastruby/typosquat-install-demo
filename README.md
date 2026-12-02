# typosquat-install-demo

A small demo from FastRuby.io and OmbuLabs: what a typosquatted gem can do during `bundle install`, and what catches it.

## What this demo does and doesn't do

The demo gem, `l18n`, has a near-miss name of `i18n` (a lowercase L in place of the i). It's harmless. Its `ext/l18n/extconf.rb` runs during `bundle install`, before any application code or tests, and does only this:

- writes one marker file, `typosquat-demo-marker.txt`, to the temp directory, with a timestamp, the process user, the working directory and the **names** of any `GITHUB_TOKEN`, `AWS_*` or `RAILS_MASTER_KEY` env vars that are set. It never reads their values.
- writes an empty Makefile so the "native extension" build succeeds.

It makes no network calls. `require "l18n"` has no side effects; it only defines a couple of formatting helpers.

## Read the post

[Spotting a Typosquat in Your Gemfile.lock | FastRuby.io](https://www.fastruby.io/blog/spotting-a-typosquat-in-your-gemfile-lock.html)

## Run it locally

You need Ruby 3.4.13 and RubyGems/Bundler 4.1.1. The gem is added on the `add-i18n-formatting-helper` branch (the open PR); `main` is the app before it.

```sh
git checkout add-i18n-formatting-helper

# Terminal 1: build a gem index from gem/pkg and serve it on localhost:9292
bin/serve

# Terminal 2
cd app && bundle install
```

Look for `Installing l18n 0.1.0 with native extensions`, then read the marker:

```sh
# macOS (Dir.tmpdir is $TMPDIR, e.g. /var/folders/.../T/)
cat "$TMPDIR/typosquat-demo-marker.txt"

# Linux
cat /tmp/typosquat-demo-marker.txt
```

To check the names in a lockfile:

```sh
ruby script/near_miss.rb app/Gemfile.lock
```

## What the CI jobs show

The workflow in `.github/workflows/demo.yml` runs on pull requests and on demand. The two install jobs start `bin/serve` first.

**bundle install runs extconf.rb.** Installs the app with `BUNDLE_FROZEN=true`, then again from scratch with `BUNDLE_DEPLOYMENT=true`, and prints the marker after each. A locked, frozen install still runs the gem's install-time code.

**no_build_extension stops extconf.rb.** Installs with `BUNDLE_NO_BUILD_EXTENSION=true` and checks that the marker is absent. It also runs `bundle check` and boots the app, so the log shows which of a default Rails app's gems break without their native extensions.

**bundler-audit.** Runs `bundler-audit check --update` on `app/Gemfile.lock`. It passes: there's no advisory for a gem nobody has reported.

**near-miss gem names.** Runs `ruby script/near_miss.rb app/Gemfile.lock`, which compares every gem name in the lockfile with the others and with `script/trusted_gems.txt` (the top gems by downloads plus names reviewed for this app). A pair is flagged when the names match after swapping lookalike characters (`1`/`l`/`i`, `0`/`o`), or when both are at least 6 characters and 2 edits or fewer apart. A pair is skipped only when both names are trusted. On the PR it fails on `l18n  ~  i18n  (homoglyph)`.

The CI env sets `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` and `RAILS_MASTER_KEY` to fake values. Real CI usually has real ones, and install-time code can read them.

## The real StubMaker gems are not in this repo

This repo contains none of the real malicious gems; for those, see [OpenSourceMalware's write-up](https://opensourcemalware.com/blog/stubmaker-rubygems-windows-infostealer).

## License

MIT. See [LICENSE](LICENSE).
