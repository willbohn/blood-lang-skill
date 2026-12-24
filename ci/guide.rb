# frozen_string_literal: true
require 'yaml'
require 'pathname'

files = ['SKILL.md', *Dir.glob('references/**/*', File::FNM_DOTMATCH).reject { |f| File.directory?(f) && !File.symlink?(f) }]
abort 'Invalid references root' if File.symlink?('references') || !File.directory?('references')
files.each do |file|
  abort 'Unsupported file' unless file == 'SKILL.md' || file.match?(%r{\Areferences/(?:[\w-]+/)*[\w-]+\.md\z})
  abort "Invalid file: #{file}" unless File.lstat(file).file? && File.size(file).between?(1, 100_000)
  text = File.read(file, encoding: 'UTF-8')
  abort "Unsafe or empty text: #{file}" if text.strip.empty? || text.match?(/[\p{Cf}\x00-\x08\x0b-\x1f]|!`|\$\{HERMES|^(?:<<<<<<< |>>>>>>> )/)
  text.scan(/\]\(([^)]+)\)/).flatten.each do |link|
    path = link.partition('#').first
    next if path.empty? || path.start_with?('https://')
    target = Pathname(file).dirname.join(path).cleanpath.to_s
    abort "Broken local link in #{file}" unless files.include?(target)
  end
end

header, body = File.read('SKILL.md').match(/\A---\n(.+?)\n---\n(# .+)\z/m)&.captures
abort 'Missing guide header' unless header && body
meta = YAML.safe_load(header)
abort 'Wrong skill' unless meta['name'] == 'blood-lang' && meta['author'] == 'Hermes'
abort 'Invalid description' unless meta['description'].to_s.match?(/\A.{1,59}\.\z/)
abort 'Missing verification' unless body.match?(/^## Verification$/)
indexed = body.scan(/\[[^\]\n]+\]\((references\/[^)#]+)(?:#[^)]*)?\)/).flatten
files.drop(1).each { |f| abort "Unindexed: #{f}" unless indexed.include?(f) }
puts "Checked #{files.size} installable Markdown files"
