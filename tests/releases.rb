# frozen_string_literal: true
# Offline regressions against the real guide and synthetic GitHub pages.
require 'minitest/autorun'
require 'json'
require 'open3'
require 'tmpdir'
require 'fileutils'
require 'stringio'
require_relative '../ci/watch'

class PinTest < Minitest::Test
  def setup
    @pin = JSON.parse(File.read('ci/releases.json'))
    @version = @pin.fetch('compiler').split.fetch(1)
    @sha = @pin.fetch('linux_x86_64_sha256')
  end

  def check(path, before, after, passes: false)
    Dir.mktmpdir do |dir|
      %w[README.md SKILL.md examples/hello examples/language references ci].each do |entry|
        FileUtils.mkdir_p(File.dirname(File.join(dir, entry)))
        FileUtils.cp_r(entry, File.join(dir, entry))
      end
      target = File.join(dir, path)
      text = File.read(target)
      edited = text.sub(before) { after }
      refute_equal text, edited, "fixture did not edit #{path}"
      File.write(target, edited)
      log, status = Open3.capture2e(RbConfig.ruby, 'ci/release.rb', '--offline', chdir: dir)
      assert_equal passes, status.success?, "#{path}: #{log}"
      assert_includes log, path unless passes
    end
  end

  def test_active_fields_not_historical_mentions
    %w[README.md SKILL.md references/language.md references/toolchain.md examples/hello/package.blood].each do |path|
      check(path, @version, '0.0.1')
    end
    check('references/toolchain.md', @sha, 'a' * 64 + "\n```\n\nHistorical: #{@sha}")
    check('references/toolchain.md', "toolchain: \"#{@version}\"", 'toolchain: "0.0.1"')
  end

  def test_media_evidence_is_independent_of_the_guide_pin
    path = 'references/bloodshot.md'
    check(path, ' | declared | ', ' | trial | ')
    row = File.readlines(path).find { |line| line.start_with?('| ') && line.split(' | ')[1] == @version }
    check(path, row, row * 2)
    check(path, row, '')
    check(path, row, row.sub(/(declared|trial) \| [^|]+ \| [^|]+ \|/, 'trial | blocked | inspected |'))
    check(path, row, row.sub(/(declared|trial) \| [^|]+ \| [^|]+ \|/, 'declared | repaired | inspected |'))
    check(path, 'Package revision: `', 'Package revision: `bad')
    check(path, /declared Blood [\d.]+/, 'declared Blood 99.99.99')
    check(path, '[tagged workspace](https://github.com/anomalyco/bloodshot/blob/v', '[tagged workspace](https://github.com/anomalyco/bloodshot/blob/v9')
    @pin['bloodshot']['v9.9.9'] = [999, 'a' * 64]
    check('ci/releases.json', /\A.*\z/m, JSON.generate(@pin), passes: true)
  end

  def test_replay_commands
    %w[examples/hello/README.md examples/language/README.md].each do |path|
      check(path, @sha, 'f' * 64)
      check(path, @pin['compiler'], 'blood 0.0.1 (#old)')
      check(path, "blood-#{@version}-linux", 'blood-0.0.1-linux')
      check(path, /\z/, "\nUnrelated: #{'a' * 64}\n", passes: true)
    end
    check('examples/hello/README.md', "download/v#{@version}", 'download/v0.0.1')
  end

  def test_invalid_snapshot_table
    [nil, [], { 'bad' => @sha }, { 'a' * 40 => 'bad' }].each do |invalid|
      check('ci/releases.json', /\A.*\z/m, JSON.generate(@pin.merge('package_snapshots' => invalid)))
    end
  end
end

class GuideCheckTest < Minitest::Test
  def validate(changed_path = nil)
    Dir.mktmpdir do |dir|
      FileUtils.cp_r(%w[SKILL.md references], dir)
      if changed_path
        path = File.join(dir, changed_path)
        original = File.read(path)
        edited = yield(original)
        refute_equal original, edited
        File.write(path, edited)
      end
      Open3.capture2e(RbConfig.ruby, File.expand_path('../ci/guide.rb', __dir__), chdir: dir)
    end
  end

  def test_complete_installable_guide_passes
    log, status = validate
    assert status.success?, log
    assert_match(/Checked \d+ installable Markdown files/, log)
  end

  def test_broken_local_link_fails
    log, status = validate('SKILL.md') { |text| text + "\n[Missing](references/no-such-file.md)\n" }
    refute status.success?
    assert_includes log, 'Broken local link in SKILL.md'
  end

  def test_missing_skill_metadata_fails
    log, status = validate('SKILL.md') { |text| text.sub(/^description:.*\n/, '') }
    refute status.success?
    assert_includes log, 'Invalid description'
  end

  def test_unindexed_reference_fails
    log, status = validate('SKILL.md') { |text| text.gsub(/\]\(references\/cli\.md\)/, '](https://example.org/)') }
    refute status.success?
    assert_includes log, 'Unindexed: references/cli.md'
  end
end

class WatchTest < Minitest::Test
  def release(id)
    { 'id' => id, 'tag_name' => "v1.0.#{id}", 'draft' => false, 'prerelease' => false,
      'published_at' => '2026-12-25T22:15:27Z', 'assets' => [] }
  end

  def setup
    empty = '4f53cda18c2baa0c0354bb5f9a3ecbe5ed12ab4d8e11ba873c2f11161202b945'
    @baseline = { 'blood' => { 'v1.0.1' => [1, empty] }, 'bloodshot' => { 'v1.0.2' => [2, empty] } }
    @pages = { 'blood' => [[release(1)]], 'bloodshot' => [[release(2)]] }
  end

  def watch(ok: false)
    log = StringIO.new
    result = Watch.run(@baseline, log, per_page: 2) do |repo, page|
      pages = @pages.fetch(repo)
      rows = pages.fetch(page - 1, [])
      next rows.call if rows.respond_to?(:call)

      link = %(<https://api.github.com/repositories/1/releases?per_page=2&page=#{page + 1}>; rel="next") if page < pages.size
      ['200', JSON.generate(rows), link]
    end
    assert_equal ok, result, log.string
    log.string
  end

  def test_both_feeds_match
    assert_includes watch(ok: true), 'bloodshot: 1 stable'
  end

  def test_all_pages_overlap_and_rerun
    @pages['bloodshot'] = [[release(4), release(2)], [release(2), release(3)],
                           [release(5).merge('prerelease' => true, 'tag_name' => 'toolchain-0.0.16'),
                            release(6).merge('draft' => true, 'published_at' => nil)], [release(3)]]
    log = watch
    assert_equal %w[v1.0.3 v1.0.4], log.scan(/outstanding (v[\d.]+)/).flatten.sort
    refute_includes log, 'freshness unknown'
    assert_equal log, watch
  end

  def test_invalid_pagination_or_metadata_cannot_signal_a_match
    ['broken', '<https://example.org/?page=2>; rel="next"',
     '<https://api.github.com/repositories/1/releases?per_page=2&page=3>; rel="last"'].each do |link|
      @pages['blood'] = [-> { ['200', JSON.generate([release(1)]), link] }]
      assert_includes watch, 'blood: freshness unknown'
    end
    @pages['blood'] = [[release(5).merge('tag_name' => "bad\n::warning::unsafe"), release(3)], [release(1)]]
    log = watch
    refute_includes log, '::warning::'
    assert_includes log, 'blood: freshness unknown'
    assert_includes log, 'blood: outstanding v1.0.3'
  end

  def test_same_asset_id_with_changed_digest
    asset = { 'name' => 'archive', 'id' => 12, 'digest' => "sha256:#{'a' * 64}", 'state' => 'uploaded' }
    @pages['blood'] = [[release(1).merge('assets' => [asset])]]
    @baseline['blood']['v1.0.1'] = Watch.fingerprint(@pages['blood'][0][0])
    watch(ok: true)
    asset['digest'] = "sha256:#{'b' * 64}"
    assert_includes watch, 'blood: changed v1.0.1'
  end

  def test_early_end_before_announced_last_page
    links = '<https://api.github.com/repositories/1/releases?per_page=2&page=2>; rel="next", ' \
            '<https://api.github.com/repositories/1/releases?per_page=2&page=3>; rel="last"'
    @pages['blood'] = [-> { ['200', JSON.generate([release(1), release(1)]), links] }, [release(1)]]
    assert_includes watch, 'blood: freshness unknown'
  end

  def test_partial_read_preserves_findings_and_checks_other_feed
    @pages['bloodshot'] = [[release(2), release(7)]]
    [%w[403 denied], ['200', '[{'], ['200', '{}'], ['200', '[]'], ['200', '[null]']].each do |response|
      @pages['blood'] = [[release(1), release(3)], -> { response }]
      log = watch
      assert_includes log, 'blood: outstanding v1.0.3'
      assert_includes log, 'blood: freshness unknown'
      assert_includes log, 'bloodshot: outstanding v1.0.7'
    end
  end

  def test_changed_asset_and_missing_reviewed_release
    asset = { 'name' => 'archive', 'id' => 12, 'digest' => "sha256:#{'a' * 64}", 'state' => 'uploaded' }
    @pages['blood'] = [[release(1).merge('assets' => [asset])]]
    @pages['bloodshot'] = [[release(3)]]
    log = watch
    assert_includes log, 'blood: changed v1.0.1'
    assert_includes log, 'bloodshot: freshness unknown'
    asset['digest'] = nil
    assert_includes watch, 'blood: freshness unknown'
  end
end
