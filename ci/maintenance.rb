# frozen_string_literal: true
# Local release intake. The only writes are private review copies outside the checkout.
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'time'
require 'base64'
require_relative 'watch'

module Maintenance
  module_function

  PROJECT = 'willbohn/blood-lang-skill'
  VERSION = /\Av(\d+\.\d+\.\d+)\z/

  class DownloadFailed < StandardError; end
  class LateWatch < Watch::Invalid; end
  class ExpiredWatch < Watch::Invalid; end

  def trigger?(run, head, allow_previous: false)
    valid = %w[repository head_repository].all? do |key|
      repo = run[key]
      repo.is_a?(Hash) && repo['id'] == 1509552706 && repo['full_name'] == PROJECT
    end
    raise Watch::Invalid unless valid && run['event'] == 'schedule' && run['head_branch'] == 'main' &&
                                run['head_sha'].is_a?(String) && run['head_sha'].match?(/\A[0-9a-f]{40}\z/) &&
                                (allow_previous || run['head_sha'] == head) && run['path'] == '.github/workflows/guide.yml' &&
                                run['status'] == 'completed' && %w[success failure].include?(run['conclusion']) &&
                                run['created_at'].is_a?(String)
    age = Time.now - Time.iso8601(run['created_at'])
    raise Watch::Invalid if age.negative?
    raise ExpiredWatch if age >= 86_400
    raise LateWatch if age > 43_200
    run['head_sha'] == head && run['conclusion'] == 'failure'
  rescue ArgumentError
    raise Watch::Invalid
  end

  def targets(pin, rows, blood, shot)
    raise Watch::Invalid unless VERSION.match?(blood) && VERSION.match?(shot) &&
                                rows['blood'].key?(blood) && rows['bloodshot'].key?(shot)
    installed = pin.fetch('compiler').split.fetch(1)
    raise Watch::Invalid if Gem::Version.new(blood.delete_prefix('v')) < Gem::Version.new(installed)
    # A stale latest endpoint must not mark a newer stable release superseded.
    { 'blood' => blood, 'bloodshot' => shot }.each do |repo, tag|
      newer = rows[repo].keys.grep(VERSION).any? do |other|
        Gem::Version.new(other.delete_prefix('v')) > Gem::Version.new(tag.delete_prefix('v'))
      end
      raise Watch::Invalid if newer
    end
    { 'blood' => blood, 'bloodshot' => shot }
  end

  def pending(pin, rows)
    batch = {}
    Watch::REPOS.each do |repo|
      current = rows.fetch(repo).transform_values { |row| Watch.fingerprint(row) }
      known = pin.fetch(repo)
      raise Watch::Invalid, "#{repo}: reviewed release missing or changed" unless known <= current
      added = current.except(*known.keys).sort.to_h
      batch[repo] = added unless added.empty?
    end
    batch
  end

  def checksum?(text, name, sha)
    text.lines.map(&:split).select { |fields| fields.last == name } == [[sha, name]]
  end

  def propose(dir, pin, compiler, sha)
    old = pin.fetch('compiler').split[1]
    version = compiler.split[1]
    path = "#{dir}/examples/hello/package.blood"
    File.write(path, File.read(path).sub(%(toolchain: "#{old}"), %(toolchain: "#{version}")))
    %w[hello language].each do |example|
      path = "#{dir}/examples/#{example}/README.md"
      text = File.read(path).sub(/^```bash\n.*?^```$/m) do |block|
        block.sub(pin.fetch('compiler'), compiler).sub(pin.fetch('linux_x86_64_sha256'), sha)
             .sub("download/v#{old}", "download/v#{version}").sub("blood-#{old}-linux", "blood-#{version}-linux")
      end
      File.write(path, text)
    end
  end

  def prepare(root, batch, create: true)
    return { wakeAgent: false } if batch.empty?

    raise Watch::Invalid if (File.expand_path(root) + '/').start_with?(Dir.pwd + '/')
    path = File.join(root, Digest::SHA256.hexdigest(JSON.generate(batch)))
    # A worker may see a later batch than its gate. Only the gate owns scheduled trials.
    return { wakeAgent: false } unless create || File.exist?(path) || File.symlink?(path)

    FileUtils.mkdir_p(root, mode: 0o700) if create
    info = File.lstat(root)
    raise Watch::Invalid unless info.directory? && info.owned? && (info.mode & 0o077).zero?
    raise Watch::Invalid if (File.realpath(root) + '/').start_with?(Dir.pwd + '/')
    flags = create ? File::WRONLY | File::CREAT : File::RDONLY
    File.open(File.join(root, 'prepare.lock'), flags | File::NOFOLLOW, 0o600) do |lock|
      lock.flock(File::LOCK_EX)
      if File.exist?(path) || File.symlink?(path)
        raise Watch::Invalid unless File.lstat(path).directory? && File.lstat("#{path}/draft.md").file? &&
                                    File.size?("#{path}/draft.md") && File.lstat("#{path}/batch.json").file? &&
                                    JSON.parse(File.read("#{path}/batch.json")) == batch
        return { wakeAgent: false, path: path }
      end
      return { wakeAgent: false } unless create

      Dir.mktmpdir('partial-', root) do |staging|
        tmp = "#{staging}/review"
        Dir.mkdir(tmp)
        File.write("#{tmp}/batch.json", JSON.pretty_generate(batch) + "\n")
        yield tmp
        raise 'Missing draft' unless File.size?("#{tmp}/draft.md")
        File.rename(tmp, path)
      end
      { wakeAgent: true, path: path }
    end
  end

  def get(url, limit: 1_000_000, file: nil)
    args = %w[curl -qfsSL --proto =https --connect-timeout 10 --max-time] + [file ? '240' : '20', '--max-filesize', limit.to_s]
    args += ['-o', file] if file
    out, status = Open3.capture2(*args, url)
    raise DownloadFailed, 'download failed' unless status.success?
    out
  end

  def api(path)
    JSON.parse(get("https://api.github.com/repos/#{path}"))
  end

  def intake(pin, scheduled:, head: `git rev-parse HEAD`.strip)
    raise Watch::Invalid unless head.match?(/\A[0-9a-f]{40}\z/)
    if scheduled
      main = api("#{PROJECT}/branches/main")
      checks = main.dig('protection', 'required_status_checks', 'checks')
      raise Watch::Invalid unless main['protected'] == true && main.dig('commit', 'sha') == head &&
                                  checks&.include?({ 'context' => 'Validate Blood guide', 'app_id' => 15368 })
      runs = api("#{PROJECT}/actions/workflows/guide.yml/runs?event=schedule&branch=main&status=completed&per_page=1")
      run = runs.fetch('workflow_runs').fetch(0)
      # A merge normally precedes the first scheduled check on its new head.
      begin
        return unless trigger?(run, head, allow_previous: true)
      rescue LateWatch
        # Never act on a stale trigger. Allow the hourly consumer to retry.
        return
      end
      raise Watch::Invalid unless `git branch --show-current`.strip == 'main' &&
                                  `git remote get-url --all origin`.strip == "https://github.com/#{PROJECT}.git" &&
                                  system('git', 'diff', '--quiet', 'HEAD', '--')
    end
    states, rows = Watch.scan(pin, $stderr)
    raise Watch::Invalid, 'incomplete inventory' if states.include?(:unknown)
    batch = pending(pin, rows)
    tags = Watch::REPOS.map do |repo|
      latest = api("anomalyco/#{repo}/releases/latest")
      tag = latest.fetch('tag_name')
      raise Watch::Invalid unless Watch.stable?(latest) && rows[repo].key?(tag) &&
                                  Watch.fingerprint(latest) == Watch.fingerprint(rows[repo][tag])
      tag
    end
    chosen = targets(pin, rows, *tags)
    # A reviewed but blocked compiler still fails the latest check, not a new review.
    return if batch.empty?
    [{ 'base' => head, 'added' => batch, 'targets' => chosen }, rows]
  end

  def archive(repo, row, name, dest)
    tag = row.fetch('tag_name')
    raise Watch::Invalid unless VERSION.match?(tag)
    sums = repo == 'blood' ? 'SHA256SUMS.txt' : "#{name}.sha256"
    url = "https://github.com/anomalyco/#{repo}/releases/download/#{tag}"
    digests = row.fetch('assets').to_h { |a| [a['name'], a['digest'].delete_prefix('sha256:')] }
    sha = digests.fetch(name)
    sums_sha = digests.fetch(sums)
    text = get("#{url}/#{sums}", limit: 65_536)
    raise Watch::Invalid, 'checksum mismatch' unless Digest::SHA256.hexdigest(text) == sums_sha &&
                                                     checksum?(text, name, sha)
    cached = File.join(File.dirname(dest), sha)
    unless File.exist?(cached)
      source = File.join(ENV['BLOOD_ARCHIVES'], sha) if ENV['BLOOD_ARCHIVES']
      if source && File.file?(source)
        FileUtils.cp(source, cached)
      else
        get("#{url}/#{name}", limit: 268_435_456, file: cached)
      end
    end
    raise Watch::Invalid, 'archive mismatch' unless Digest::SHA256.file(cached).hexdigest == sha
    FileUtils.ln(cached, dest, force: true)
    sha
  end

  def probe(dir, kind, version, *args)
    command = %w[timeout -k 5 360 bwrap --unshare-all --die-with-parent --new-session --clearenv
                 --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64
                 --dev /dev --proc /proc --size 4294967296 --tmpfs /tmp --chdir /tmp]
    if (media = ENV['BLOOD_MEDIA_ROOT'])
      if kind == 'cli'
        command += ['--ro-bind', "#{media}/ff/usr/lib", '/ff']
      elsif kind == 'source'
        %w[include lib].each do |part|
          command += ['--overlay-src', "/usr/#{part}", '--overlay-src', "#{media}/wgpu/#{part}", '--ro-overlay', "/usr/#{part}"]
        end
        command += %w[--setenv VK_DRIVER_FILES /usr/share/vulkan/icd.d/lvp_icd.json]
      end
    end
    command += ['--ro-bind', dir, '/in', '--ro-bind', "#{dir}/inputs", '/inputs',
                '--ro-bind', File.expand_path('ci/trial.sh'), '/trial', '--setenv', 'TRIAL_VERSION', version,
                '/bin/bash', '/trial', kind, version, *args]
    # Bound untrusted output independently of the scratch filesystem.
    Open3.popen2e(*command, rlimit_fsize: 536_870_912, rlimit_core: 0) do |input, output, child|
      input.close
      out = output.read(1_048_577).to_s.force_encoding('UTF-8')
      output.close
      [child.value.success? && out.bytesize <= 1_048_576, out.scrub]
    end
  end

  def blood(dir, version, report)
    inputs = "#{dir}/inputs"
    manifest = File.read('examples/hello/package.blood').sub(/toolchain: "[\d.]+"/, %(toolchain: "#{version}"))
    File.write("#{inputs}/package.blood", manifest)
    FileUtils.cp(Dir['tests/upgrade/*.blood'], inputs)
    builds = %w[hello language regressions].map do |kind|
      if kind == 'regressions'
        replay = File.read('tests/upgrade.md')[%r{^cp /work/pairs\.blood .*?(?=^CHECK$)}m]
      else
        FileUtils.cp("examples/#{kind}/main.blood", inputs)
        replay = File.read("examples/#{kind}/README.md")[/^"\$b" pkg lock --offline\n.*?(?=^REPLAY$)/m]
        replay = replay&.sub('no impl of `std.Eq` for ', 'required trait for ') if version == '0.0.22'
      end
      raise Watch::Invalid unless replay
      File.write("#{inputs}/replay", replay)
      ok, out = probe(dir, kind, version)
      build = out.lines.first.to_s.chomp
      ok &&= build[Watch::BUILD, 1] == version
      report["Blood #{version} #{kind}"] = [ok, out]
      build if ok
    end
    builds.first if builds.uniq.size == 1
  end

  def compiler(dir, rows, version)
    archive('blood', rows.fetch('blood').fetch("v#{version}"), "blood-#{version}-linux-x86_64.tar.gz", "#{dir}/compiler.tar.gz")
  end

  def media(dir, rows, shot, latest, report, review, snapshots)
    row = rows['bloodshot'].fetch("v#{shot}")
    begin
      archive('bloodshot', row, "bloodshot-#{shot}-linux-x64.tar.gz", "#{dir}/cli.tar.gz")
      report['Packaged CLI'] = probe(dir, 'cli', shot)
    rescue Watch::Invalid, KeyError => e
      report['Packaged CLI'] = [false, e.message]
    end
    archive('bloodshot', row, "bloodshot-source-#{shot}.tar.gz", "#{dir}/source.tar.gz")
    ok, metadata = probe(dir, 'metadata', shot)
    match = metadata.match(/\A(\d+\.\d+\.\d+) ([a-f0-9]{40})\n\z/)
    raise Watch::Invalid, 'missing or invalid Bloodshot source metadata' unless ok && match
    declared, rev = match.captures
    snapshot = snapshots[rev]
    raise Watch::Invalid, 'unreviewed package snapshot' unless snapshot && Watch::SHA.match?(snapshot)
    get("https://codeload.github.com/anomalyco/blood/tar.gz/#{rev}", limit: 268_435_456, file: "#{dir}/pkg.tar.gz")
    raise Watch::Invalid, 'package snapshot mismatch' unless Digest::SHA256.file("#{dir}/pkg.tar.gz").hexdigest == snapshot
    trials = {}
    [declared, latest].uniq.each do |version|
      # The preceding rollback may have left a different compiler in this slot.
      compiler(dir, rows, version)
      ok, output = probe(dir, 'source', version, shot, rev, declared)
      stores = output.scan(%r{^Workspace store: /tmp/cache/v1/ws/[^/\s]+/(f\d+)$}).flatten
      built = stores.one? && output.lines.first.to_s.chomp[Watch::BUILD, 1] == version && output.include?("\nSource build passed\n")
      if ok && built && (preview = output.match(/^Preview: ([A-Za-z0-9+\/=]+)\n\z/))
        File.binwrite("#{review}/frame-#{version}.png", Base64.strict_decode64(preview[1]))
        output = preview.pre_match
      else
        ok = false
      end
      repaired = output.include?("\nRetry with Bloodshot") ? ', scratch repair' : ''
      source = repaired.empty? ? 'built' : 'repaired'
      trials[version] = { source: built ? source : 'blocked', still: built ? (ok ? 'uninspected' : 'failed') : 'not run',
                          store: stores.one? ? stores.first : 'unknown' }
      report["Source (declared #{declared}, trial #{version}#{repaired})"] = [built, output]
      report["Rendered frame (#{version})"] = [built ? ok : nil, built ? output.lines.last(3).join : 'Source build failed']
    rescue Watch::Invalid, KeyError => e
      trials[version] = { source: 'untested', still: 'not run', store: 'unknown' }
      report["Source (#{version})"] = [false, e.message]
      report["Rendered frame (#{version})"] = [nil, 'No compiler']
    end
    record = { bloodshot: shot, declared: declared, package_revision: rev, platform: RUBY_PLATFORM,
               checked: Time.now.utc.to_date.iso8601, trials: trials }
    File.write("#{review}/compatibility.json", JSON.pretty_generate(record) + "\n")
  end

  def synced?(installed)
    return false if File.symlink?(File.join(installed, 'references'))
    files = ->(root) { Dir.glob('references/**/*', File::FNM_DOTMATCH, base: root).sort + ['SKILL.md'] }
    expected = files.call('.')
    expected == files.call(installed) && expected.all? do |path|
      copy = File.join(installed, path)
      !File.symlink?(copy) && (File.directory?(path) ? File.directory?(copy) : File.file?(copy) && FileUtils.compare_file(path, copy))
    end
  end

  def draft(dir, tags, report)
    File.write("#{dir}/results.json", JSON.pretty_generate(report) + "\n")
    File.open("#{dir}/draft.md", 'w') do |file|
      file.puts "## What changes and why?\n\nReview Blood #{tags['blood']} with Bloodshot #{tags['bloodshot']}."
      file.puts "\n## How did you check it?\n\nLocal Linux x86-64 trials, #{Time.now.utc.iso8601}."
      report.each do |label, (ok, _)|
        file.puts "- #{label}: #{ok.nil? ? 'not run' : (ok ? 'passed' : 'blocked')}"
      end
      file.puts "\nReview the diagnostics and document guidance changes before submitting. A frame probe is not visual review."
      file.puts "\n## Sources and AI assistance\n"
      tags.each { |repo, tag| file.puts "- https://github.com/anomalyco/#{repo}/releases/tag/#{tag}" }
      file.puts "\nGenerated by ci/maintenance.rb. Describe AI edits and independent agent review. Do not imply human approval."
    end
  end

  def trial(dir, pin, batch, rows)
    tags = batch.fetch('targets')
    latest, shot = tags.values_at('blood', 'bloodshot').map { |tag| tag.delete_prefix('v') }
    old = pin.fetch('compiler').split[1]
    report = {}
    copy = "#{dir}/candidate"
    Dir.mkdir(copy)
    # Do not include ignored local notes, media, caches or unrelated untracked files.
    files, status = Open3.capture2('git', 'ls-files', '-z')
    raise Watch::Invalid unless status.success? && !files.empty?
    files.split("\0").each do |path|
      raise Watch::Invalid unless File.lstat(path).file? && File.realpath(path).start_with?(Dir.pwd + '/')
      FileUtils.mkdir_p(File.dirname("#{copy}/#{path}"))
      FileUtils.cp(path, "#{copy}/#{path}")
    end
    FileUtils.cp_r(copy, "#{dir}/original")
    Dir.mktmpdir('blood-native-') do |scratch|
      Dir.mkdir("#{scratch}/inputs")
      begin
        { 'UPGRADE.md' => 'UPGRADE.txt', 'api-diff.txt' => 'api-diff.txt' }.each do |name, local|
          asset = rows['blood']["v#{latest}"]['assets'].find { |a| a['name'] == name }
          next unless asset

          notes = get("https://github.com/anomalyco/blood/releases/download/v#{latest}/#{name}", limit: 8_388_608)
          raise Watch::Invalid, 'release notes digest mismatch' unless asset['digest'] == "sha256:#{Digest::SHA256.hexdigest(notes)}"
          File.write("#{dir}/#{local}", notes)
        end
        versions = old == latest ? [latest] : [old, latest, old]
        builds = versions.each_with_index.map do |version, i|
          sha = compiler(scratch, rows, version)
          raise Watch::Invalid if version == old && sha != pin['linux_x86_64_sha256']
          if version != old
            # Use the original manifest, never the repinned compatibility probe.
            FileUtils.cp(%w[examples/hello/package.blood examples/hello/main.blood], "#{scratch}/inputs")
            report['Hello pin-only rewrite preview'] = probe(scratch, 'rewrite', version, old)
          end
          pass = {}
          actual = blood(scratch, version, pass)
          report.merge!(pass.transform_keys { |k| i == 2 ? "Rollback #{k}" : k })
          raise Watch::Invalid, 'baseline replay failed' if i.zero? && actual != pin['compiler']
          [actual, sha]
        end
        build, sha = builds.fetch(versions.index(latest))
        good = builds.first.first == pin['compiler'] && builds.first == builds.last && !build.nil? &&
               (old == latest || %w[hello language regressions].all? do |kind|
                 report.fetch("Blood #{old} #{kind}") == report.fetch("Rollback Blood #{old} #{kind}")
               end)
        report[old == latest ? 'Pinned compiler identity' : 'Compiler identity and rollback control'] = [good, builds]
        propose(copy, pin, build, sha) if good && latest != old && report.fetch('Hello pin-only rewrite preview').first
      rescue Watch::Invalid, KeyError => e
        report['Compiler verification'] = [false, e.message]
      end
      begin
        media(scratch, rows, shot, latest, report, dir, pin.fetch('package_snapshots'))
      rescue Watch::Invalid, KeyError => e
        report['Bloodshot verification'] = [false, e.message]
      end
    end
    draft(dir, tags, report)
  end

  def completed?(path)
    %w[draft.md outcome.md].all? do |name|
      file = File.join(path, name)
      !File.symlink?(file) && File.file?(file) && !File.read(file, 65_536).to_s.strip.empty?
    end
  end

  def run(root, pin, scheduled: true, gate: false)
    batch, rows = intake(pin, scheduled: scheduled)
    return { wakeAgent: false } unless batch

    result = prepare(root, batch, create: gate || !scheduled) do |dir|
      trial(dir, pin, batch, rows)
      # A new main or release during the long probes invalidates this candidate.
      raise Watch::Invalid if scheduled && intake(pin, scheduled: true)&.first != batch
    end
    return result unless gate

    path = result.fetch(:path)
    { wakeAgent: !completed?(path), batch: File.basename(path) }
  end
end

if $PROGRAM_NAME == __FILE__
  File.umask(0o077)
  mode, root = ARGV
  abort 'Usage: ruby ci/maintenance.rb --gate|--prepare|--manual|--compare PATH' unless
    ARGV.length == 2 && %w[--gate --prepare --manual --compare].include?(mode)
  if mode == '--compare'
    abort 'Installed files differ. Preserve local edits.' unless Maintenance.synced?(root)
    puts 'Skill and references match byte for byte'
    exit
  end
  begin
    puts JSON.generate(Maintenance.run(File.expand_path(root), Watch.baseline, scheduled: mode != '--manual', gate: mode == '--gate'))
  rescue Maintenance::ExpiredWatch
    abort 'Maintenance blocked: no fresh scheduled Blood guide check in 24 hours. No baseline change.'
  rescue StandardError => e
    abort "Maintenance blocked: freshness or trial incomplete (#{e.class}). No baseline change."
  end
end
