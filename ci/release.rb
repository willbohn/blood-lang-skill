# frozen_string_literal: true
# Check the active fields offline, or also compare GitHub's releases/latest on stdin.
require_relative 'watch'

def section(path, heading)
  body = File.read(path).partition("\n## #{heading}\n").last.split(/^## /, 2).first
  abort "Missing #{heading} in #{path}" unless body
  body
end

def expect(path, text, pattern, expected)
  abort "Missing, stale or duplicate #{expected} in #{path}" unless text.scan(pattern).flatten == [expected]
end

abort 'Usage: ruby ci/release.rb [--offline]' unless ARGV.empty? || ARGV == ['--offline']
pin = Watch.baseline
compiler = pin.fetch('compiler')
version = compiler[Watch::BUILD, 1]
sha = pin.fetch('linux_x86_64_sha256')
abort 'Invalid compiler pin in ci/releases.json' unless version && sha.match?(/\A[a-f0-9]{64}\z/)
tag = "v#{version}"
abort 'Untracked compiler pin in ci/releases.json' unless pin.fetch('blood').key?(tag)
archive = "blood-#{version}-linux-x86_64.tar.gz"
url = 'https://github.com/anomalyco/blood/releases'

# The installed table is the compatibility record. A blocked trial is evidence,
# not a reason to replace the declared toolchain with the guide's compiler.
path = 'references/bloodshot.md'
media = section(path, 'Compiler compatibility')
# A newer reviewed release can be blocked. Keep the last supported workspace.
shot = File.read(path)[/\A# Build Bloodshot (\d+\.\d+\.\d+) on Linux$/, 1]
abort "Missing reviewed Bloodshot release in #{path}" unless shot && pin.fetch('bloodshot').key?("v#{shot}")
revision = media[/^Package revision: `([a-f0-9]{40})`/, 1]
abort "Unreviewed package revision in #{path}" unless pin['package_snapshots'].key?(revision)
expect(path, media, %r{https://github\.com/anomalyco/bloodshot/blob/v([^/]+)/workspace\.blood}, shot)
rows = media.lines.grep(/^\|/).map(&:strip)
abort "Invalid compatibility table in #{path}" unless rows.shift == '| Bloodshot | Blood | Role | Source | Still | Store | Checked |' &&
                                                    rows.shift == '|---|---|---|---|---|---|---|'
seen = {}
rows.each do |row|
  fields = row.delete_prefix('| ').delete_suffix(' |').split(' | ')
  release, blood, role, source, still, store, date = fields
  valid = fields.size == 7 && row == "| #{fields.join(' | ')} |" && release == shot &&
          pin['blood'].key?("v#{blood}") && !seen.key?(blood) && %w[declared trial].include?(role) &&
          %w[built repaired blocked untested].include?(source) && ['inspected', 'not run', 'failed', 'uninspected'].include?(still) &&
          /\A\d{4}-\d{2}-\d{2}\z/.match?(date) && Date.iso8601(date).iso8601 == date
  if %w[built repaired].include?(source)
    valid &&= /\Af\d+\z/.match?(store) && !(role == 'declared' && source == 'repaired')
  else
    valid &&= still == 'not run' && (store == 'unknown' || (source == 'blocked' && /\Af\d+\z/.match?(store)))
  end
  abort "Invalid compiler evidence in #{path}" unless valid
  seen[blood] = role
rescue Date::Error
  abort "Invalid date in #{path}"
end
declared = seen.select { |_, role| role == 'declared' }.keys
abort "Missing declared or active compiler in #{path}" unless declared.one? && seen.key?(version)
expect(path, media, /declared Blood (\d+\.\d+\.\d+)/, declared.first)

path = 'examples/hello/package.blood'
expect(path, File.read(path), /^[ \t]*toolchain[ \t]*:[ \t]*(.*)$/, %Q("#{version}"))
expect('README.md', section('README.md', 'Try the first repair'), /examples were tested with \*\*Blood ([^*]+)\*\*/, version)
expect('SKILL.md', section('SKILL.md', 'Prerequisites'), /This guide was tested with Blood (\S+)\./, version)
path = 'references/language.md'
expect(path, File.read(path).split(/^## /, 2).first, /with the \[Blood (\S+) toolchain\]\(toolchain.md\)/, version)
expect(path, section(path, 'Replay results'), /`blood --version` printed `([^`]+)`/, compiler)

path = 'references/toolchain.md'
intro = File.read(path).split(/^## /, 2).first
expect(path, intro, /The examples use (\[Blood [^\n]+?\]\([^)]+\))/, "[Blood #{version}](#{url}/tag/#{tag})")
expect(path, intro, /\[migration notes\]\(([^)]+)\)/, "#{url}/download/#{tag}/UPGRADE.md")
expect(path, intro, /minimum checkout pin is `(\d+\.\d+\.\d+)`/, pin.fetch('minimum_checkout_pin'))
expect(path, section(path, 'Choose an installation'), /`blood toolchain install (\S+)`/, version)
expect(path, section(path, 'Read the manifest'), /pins `toolchain: "([^"]+)"`/, version)
replay = section(path, 'Replay on Arch Linux')
expect(path, replay, /It verifies `([^`]+)` before extraction/, archive)
expect(path, replay, /The SHA-256 below [^\n]+\n\n```text\n([^\n]+)\n```/, sha)
expect(path, section(path, 'Results'), /^\| `blood --version` \| `([^`]+)` \|$/, compiler)

%w[hello language].each do |example|
  path = "examples/#{example}/README.md"
  bash = File.read(path)[/^```bash\n(.*?)^```$/m, 1] or abort "Missing replay in #{path}"
  if example == 'hello'
    expect(path, bash, /^url=(.*)$/, "#{url}/download/#{tag}")
    expect(path, bash, /^archive=(.*)$/, archive)
  else
    expect(path, bash, /^archive=(.*)$/, "${scratch:?Set scratch to the absolute hello scratch path}/#{archive}")
  end
  expect(path, bash, /^printf '%s  %s\\n' (\S+) "\$archive" \| sha256sum -c -$/, sha)
  expect(path, bash, /^"\$b" --version \| tee version\ngrep -Fxq '([^']+)' version$/, compiler)
end

if ARGV.empty?
  begin
    release = JSON.parse($stdin.read)
    latest = release.fetch('tag_name')
    raise unless Watch.stable?(release) && latest.match?(/\Av\d+\.\d+\.\d+\z/)
    fingerprint = Watch.fingerprint(release)
    abort "Blood #{latest} is latest, expected #{tag}. See README.md#updating-the-guide" unless latest == tag
    assets = release.fetch('assets').select { |asset| asset.fetch('name') == archive }
    raise unless assets.size == 1
    abort "Changed SHA-256 for #{archive}" unless assets.first['digest'] == "sha256:#{sha}"
    abort "Changed release or assets for #{tag}" unless fingerprint == pin['blood'][tag]
  rescue StandardError
    abort 'Blood freshness unknown: invalid or incomplete latest release'
  end
end
puts "Blood #{tag} (#{ARGV.empty? ? 'latest' : 'offline'}): manifest, active guides, replays and Linux x86-64 digest match"
