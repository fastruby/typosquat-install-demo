# Harmless demo from https://github.com/fastruby/typosquat-install-demo
#
# RubyGems runs this file while installing the gem (including under
# `bundle install`), before any application code or tests run. It shows what
# install-time code can see. All it does is:
#
#   1. Write one marker file, File.join(Dir.tmpdir, "typosquat-demo-marker.txt"),
#      with a timestamp, the process user, the working directory and the NAMES
#      (never the values) of any set GITHUB_TOKEN, AWS_* or RAILS_MASTER_KEY
#      env vars.
#   2. Write an empty Makefile so the "native extension" build succeeds.
#
# It makes no network calls and reads no env var values.
require "etc"
require "time"
require "tmpdir"

marker = File.join(Dir.tmpdir, "typosquat-demo-marker.txt")
env_names = ENV.keys.select do |name|
  name == "GITHUB_TOKEN" || name == "RAILS_MASTER_KEY" || name.start_with?("AWS_")
end

File.write(marker, <<~MARKER)
  typosquat-install-demo: extconf.rb ran during gem install
  time: #{Time.now.iso8601}
  user: #{Etc.getlogin || ENV["USER"]}
  pwd: #{Dir.pwd}
  env var names seen: #{env_names.sort.join(", ")}
MARKER

warn "typosquat-install-demo: extconf.rb ran, marker written to #{marker}"

File.write("Makefile", <<~MAKEFILE)
  all:
  \t@:
  install:
  \t@:
  clean:
  \t@:
MAKEFILE
