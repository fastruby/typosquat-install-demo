#!/usr/bin/env ruby
# Flags gem names in a Gemfile.lock that look like other gem names.
# Usage: ruby script/near_miss.rb path/to/Gemfile.lock
# Stdlib only, no network. Compares each lockfile name against every other
# lockfile name and against script/trusted_gems.txt (popular gems plus names
# already reviewed). A pair is skipped only when both names are trusted.
require "set"

# Damerau-Levenshtein distance (optimal string alignment variant).
def distance(a, b)
  d = Array.new(a.size + 1) { |i| [i] + [0] * b.size }
  (0..b.size).each { |j| d[0][j] = j }
  (1..a.size).each do |i|
    (1..b.size).each do |j|
      cost = a[i - 1] == b[j - 1] ? 0 : 1
      d[i][j] = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost].min
      if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]
        d[i][j] = [d[i][j], d[i - 2][j - 2] + 1].min
      end
    end
  end
  d[a.size][b.size]
end

# Collapse characters that look alike: 1/l/i become "l", 0 becomes "o".
def homoglyphs(name) = name.downcase.tr("1i0", "llo")

def reason(name, known)
  return "homoglyph" if homoglyphs(name) == homoglyphs(known)
  dist = distance(name, known)
  "distance #{dist}" if dist <= 2 && [name, known].all? { |n| n.size >= 6 }
end

lockfile = File.read(ARGV.fetch(0) { abort "usage: #{$0} path/to/Gemfile.lock" })
names = lockfile.scan(/^    ([^\s(]+) \(/).flatten.uniq
trusted = File.readlines(File.join(__dir__, "trusted_gems.txt"), chomp: true)
  .reject { |line| line.empty? || line.start_with?("#") }
seen = Set.new
flagged = false

names.product((names + trusted).uniq).each do |name, known|
  next if name == known || !seen.add?([name, known].sort)
  next if trusted.include?(name) && trusted.include?(known)
  if (why = reason(name, known))
    name, known = known, name if trusted.include?(name)
    puts "#{name}  ~  #{known}  (#{why})"
    flagged = true
  end
end

exit(flagged ? 1 : 0)
