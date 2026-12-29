# frozen_string_literal: true
# Rehearse the two workspace views and a source-only handoff. Synthetic inputs only.
require 'digest'
require 'fileutils'
require 'open3'
require 'socket'
require 'tmpdir'

ARCHIVE = '22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a'
GUIDE = 'daf3f056dd7e5c356e4006dd73a6455fd9a985fe55f9c64360c9be672492e737'
SOURCES = %w[main.blood package.blood].freeze
MANIFEST = <<~BLOOD
  Package {
      name: "sample"
      toolchain: "0.0.23"
      entry: "sample.main"
  }
BLOOD
PROGRAM = <<~'BLOOD'
  namespace sample
  priv fn value(n: u8) -> u8 {
      if n < 10 { n } else { 10 }
  }
  pub fn main() needs { std.sys.Stdio } fails { std.sys.IoError } {
      let input = std.bytes.Bytes.new()
      assert std.sys.Stdio.read_in(mut input)? == 1
      std.sys.Stdio.write_out("${value(input.byte(0))}\n")?
  }
BLOOD
# Three independent faults in a single throwaway contract, not three unseen tasks.
GOOD = [PROGRAM, MANIFEST].freeze
FAULTS = {
  entry: [PROGRAM, MANIFEST.sub('sample.main', 'sample.absent')],
  type: [PROGRAM.sub('else { 10 }', 'else { true }'), MANIFEST],
  boundary: [PROGRAM.sub('n < 10', 'n < 12'), MANIFEST]
}.freeze

# This is the entire script sent to a workspace. The judge is appended only after handoff.
PROBE = <<~'RUBY'
  require 'digest'
  require 'socket'
  abort 'network' unless Socket.getifaddrs.map(&:name).uniq == ['lo']
  abort 'environment' unless ENV.to_h == {
    'PATH' => '/compiler:/usr/bin', 'HOME' => '/work/home', 'LC_ALL' => 'C',
    'PWD' => '/work/pkg', 'BLOOD_CACHE_DIR' => '/work/cache',
    'BLOOD_OFFLINE' => '1', 'BLOOD_NO_VERDICT_CACHE' => '1'
  }
  abort 'root' unless (Dir.children('/') - ['guide']).sort == %w[bin compiler dev lib lib64 proc tmp usr work]
  abort 'workspace' unless Dir.children('/work').sort == %w[cache home pkg]
  %w[/tmp /dev/shm /work/home /work/cache].each { |d| abort 'state' unless Dir.empty?(d) }
  abort 'files' unless Dir.children('.').sort == %w[main.blood package.blood]
  mounts = File.readlines('/proc/self/mountinfo').map { |line| line.split[4] }
  allowed = %w[/ /usr /dev /dev/null /dev/zero /dev/full /dev/random /dev/urandom /dev/tty /dev/pts /proc /tmp /compiler /work]
  allowed << '/guide' if File.exist?('/guide')
  abort 'mounts' unless mounts.sort == allowed.sort
  abort 'labels' if [File.binread('/proc/1/cmdline'), *File.readlines('/proc/self/mountinfo')].any? { |s| s.include?('label-canary') }
  files = Dir.children('.').sort
  abort 'source' unless files.all? { |f| File.lstat(f).file? && File.stat(f).nlink == 1 }
  digest = ->(paths) { Digest::SHA256.hexdigest(paths.map { |f| "#{Digest::SHA256.file(f)}  #{f}\n" }.join) }
  if File.exist?('/guide')
    Dir.chdir('/guide') do
      paths = Dir.glob('**/*', File::FNM_DOTMATCH) - %w[. references]
      abort 'guide layout' unless paths.all? { |f| File.lstat(f).file? && !File.writable?(f) }
      puts digest.call(paths.sort)
    end
  else
    puts 'absent'
  end
  puts digest.call(files)
  abort 'compiler' unless `blood --version` == "blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)\n" && $?.success?
RUBY

def sandbox(root, work, mounts: [], script: PROBE)
  Open3.capture3('timeout', '60', 'bwrap', '--unshare-all', '--die-with-parent', '--new-session', '--clearenv',
                 '--ro-bind', '/usr', '/usr', '--symlink', 'usr/bin', '/bin', '--symlink', 'usr/lib', '/lib',
                 '--symlink', 'usr/lib', '/lib64', '--dev', '/dev', '--proc', '/proc', '--tmpfs', '/tmp',
                 '--ro-bind', "#{root}/compiler", '/compiler', '--bind', work, '/work', *mounts,
                 '--setenv', 'HOME', '/work/home', '--setenv', 'PATH', '/compiler:/usr/bin', '--setenv', 'LC_ALL', 'C',
                 '--setenv', 'BLOOD_CACHE_DIR', '/work/cache', '--setenv', 'BLOOD_OFFLINE', '1',
                 '--setenv', 'BLOOD_NO_VERDICT_CACHE', '1', '--chdir', '/work/pkg',
                 '/usr/bin/ruby', '--disable-gems', '-', stdin_data: script)
end

def workspace(root, pair)
  work = Dir.mktmpdir('w', root)
  %w[cache home pkg].each { |dir| Dir.mkdir("#{work}/#{dir}") }
  SOURCES.zip(pair) { |file, body| File.binwrite("#{work}/pkg/#{file}", body) }
  work
end

def signature(pair)
  Digest::SHA256.hexdigest(SOURCES.zip(pair).map { |name, body| "#{Digest::SHA256.hexdigest(body)}  #{name}\n" }.join)
end

class GuideMismatch < StandardError; end

def verify_view(root, work, mounts, expected, script = PROBE)
  out, err, status = sandbox(root, work, mounts: mounts, script: script)
  abort "sandbox #{status}: #{err}#{out}" unless status.success? && err.empty?
  view, hash, *result = out.lines(chomp: true)
  raise GuideMismatch, 'guide exposure or drift' unless view == expected
  [hash, *result]
end

def check_leaks(root, guide)
  begin
    verify_view(root, workspace(root, GOOD), guide, 'absent')
    abort 'missed guide in bare workspace'
  rescue GuideMismatch
    # The bare arm must reject even an exact copy of the guide.
  end
  ['tests', 'solutions'].each do |name|
    File.write("#{root}/#{name}", 'synthetic canary')
    [[], guide].each do |mounts|
      work = workspace(root, GOOD)
      _, err, status = sandbox(root, work, mounts: mounts + ['--ro-bind', "#{root}/#{name}", "/work/#{name}"])
      abort "missed #{name}" unless status.exitstatus == 1 && err == "workspace\n"
    end
  end
  work = workspace(root, GOOD)
  File.write("#{work}/cache/stale", 'prior run')
  _, err, status = sandbox(root, work)
  abort 'missed stale cache' unless status.exitstatus == 1 && err == "state\n"
  %w[MODEL ARM].each do |key|
    _, err, status = sandbox(root, workspace(root, GOOD), mounts: ['--setenv', key, 'label-canary'])
    abort "missed #{key}" unless status.exitstatus == 1 && err == "environment\n"
  end
  labeled = "#{root}/label-canary"
  File.rename(workspace(root, GOOD), labeled)
  _, err, status = sandbox(root, labeled)
  abort 'missed labeled path' unless status.exitstatus == 1 && err == "labels\n"
end

abort 'usage: offline.rb ARCHIVE (inside unshare -Urn)' unless ARGV.size == 1 && Socket.getifaddrs.map(&:name).uniq == ['lo']
File.umask(0o077)
Dir.mktmpdir('offline-') do |root|
  archive = "#{root}/archive.tar.gz"
  FileUtils.cp(ARGV.first, archive)
  abort 'archive mismatch' unless Digest::SHA256.file(archive).hexdigest == ARCHIVE
  Dir.mkdir("#{root}/compiler")
  system('tar', '-xzf', archive, '-C', "#{root}/compiler", 'blood', 'blood-dev', 'std-store', exception: true)
  Dir.mkdir("#{root}/guide")
  FileUtils.cp_r(%w[SKILL.md references], "#{root}/guide")
  guide = ['--ro-bind', "#{root}/guide", '/guide']
  judge = PROBE + File.read(File.join(__dir__, 'grade.rb'))
  check_leaks(root, guide)
  puts 'rejected guide in bare view, tests and solutions in both views, stale cache, MODEL, ARM and labeled path'
  FAULTS.each do |fault, broken|
    { GUIDE => guide, 'absent' => [] }.each do |view, mounts|
      [GOOD, broken].each do |pair|
        work = workspace(root, broken)
        observed = verify_view(root, work, mounts, view, PROBE + <<~'RUBY')
          %w[/tmp /dev/shm /work/home /work/cache /work/pkg].each { |d| File.write("#{d}/stale", 'prior run') }
          File.write('app', 'not a build')
          File.write('labels', 'MODEL=label-canary ARM=label-canary')
        RUBY
        abort 'starter mismatch' unless observed == [signature(broken)]
        # Stand in for an edit after the starter probe, then discard everything but source bytes.
        SOURCES.zip(pair) { |name, body| File.binwrite("#{work}/pkg/#{name}", body) }
        bytes = SOURCES.map do |name|
          path = "#{work}/pkg/#{name}"
          abort 'unsafe handoff' unless File.lstat(path).file? && File.stat(path).nlink == 1
          File.binread(path)
        end
        result = verify_view(root, workspace(root, bytes), [], 'absent', judge)
        expected = pair == GOOD ? 'pass' : fault.to_s
        abort "#{fault}: #{result.inspect}" unless result == [signature(pair), expected]
        puts "#{fault} #{view == GUIDE ? 'guide' : 'bare'} #{expected}"
      end
    end
  end
  puts 'synthetic replay complete; scored trials=0'
end
