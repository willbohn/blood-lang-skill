# frozen_string_literal: true
# Compare the active guide and replays with GitHub's releases/latest JSON on stdin.
require 'json'

release = JSON.parse($stdin.read)
tag = release.fetch('tag_name')
abort 'Expected a published Blood release' unless tag.match?(/\Av\d+\.\d+\.\d+\z/) &&
  release.fetch('draft') == false && release.fetch('prerelease') == false
version = tag.delete_prefix('v')
pins = File.read('examples/hello/package.blood').scan(/^\s*toolchain:\s*"([^"]+)"/).flatten
abort "Blood #{tag} is latest, found #{pins.inspect}. Follow README.md#updating-the-guide" unless pins == [version]

archive = "blood-#{version}-linux-x86_64.tar.gz"
asset = release.fetch('assets').find { |item| item.fetch('name') == archive }
digest = asset && asset['digest']
abort "Missing release digest for #{archive}" unless digest&.match?(/\Asha256:[0-9a-f]{64}\z/)
sha = digest.delete_prefix('sha256:')

%w[examples/hello/README.md examples/language/README.md].each do |path|
  text = File.read(path)
  abort "Stale archive or version in #{path}" unless text.include?(archive) && text.include?("blood #{version} (#")
  abort "Wrong SHA-256 in #{path}" unless text.scan(/\b[0-9a-f]{64}\b/) == [sha]
end
abort 'Stale hello download URL' unless File.read('examples/hello/README.md').include?("/releases/download/#{tag}\n")
%w[README.md SKILL.md references/toolchain.md references/language.md].each do |path|
  abort "Update Blood version in #{path}" unless File.read(path).match?(/\b[Bb]lood #{Regexp.escape(version)}\b/)
end
guide = File.read('references/toolchain.md')
abort 'Stale toolchain pin' unless guide.include?(%Q(toolchain: "#{version}")) && guide.include?("/releases/tag/#{tag})")
abort 'Stale toolchain digest' unless guide.include?(sha) && guide.include?(archive)
puts "Blood #{tag}: manifest, active guides, replays and Linux x86-64 digest match"
