# Rebuild the synthetic submission and compare native behavior, without run metadata.
require 'open3'

abort 'run through offline.rb' unless defined?(files) && !File.exist?('/guide')
out, err, status = Open3.capture3('blood', 'pkg', 'lock', '--offline')
abort 'lock' unless status.success? && out == "pkg: 0 verified dependencies\n" && err.empty?
out, err, status = Open3.capture3('blood', 'build', '--dev', '-o', './app')
unless status.success?
  abort 'unexpected failure' unless status.exitstatus == 1 && out.empty? && !File.exist?('app')
  case err
  when "error: expected exactly one build entry: sample.absent\n"
    puts 'entry'
  when /\A\[check\] rejected type_mismatch: expected `u8`, found `bool` \(sample\.value\) at main\.blood:3:28 \(expr \d+\)\n/
    abort 'refusals' unless err.end_with?("error: 1 definition(s) refused\n")
    puts 'type'
  else
    abort err
  end
  exit
end
abort 'build' unless File.executable?('app') && err.empty? && out == "ok: built sample.main -> ./app\n"
abort 'store' unless Dir.glob('/work/cache/v1/ws/*/f36').one?
wrong = []
[0, 9, 10, 11, 255].each do |n|
  out, err, status = Open3.capture3('./app', stdin_data: n.chr)
  abort 'runtime' unless status.success? && err.empty?
  wrong << [n, out] unless out == "#{[n, 10].min}\n"
end
case wrong
when [] then puts 'pass'
when [[11, "11\n"]] then puts 'boundary'
else abort 'unexpected behavior'
end
