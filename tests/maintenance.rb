# frozen_string_literal: true
# Exercise the same decision and draft paths as a scheduled run without using GitHub.
require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require_relative '../ci/maintenance'

class MaintenanceTest < Minitest::Test
  def setup
    @pin = Watch.baseline
    @rows = Watch::REPOS.to_h do |repo|
      tag = @pin[repo].keys.last
      row = { 'id' => 12, 'tag_name' => tag, 'assets' => [], 'draft' => false, 'prerelease' => false,
              'published_at' => '2026-12-26T00:00:00Z' }
      @pin[repo] = { tag => Watch.fingerprint(row) }
      [repo, { tag => row }]
    end
  end

  def test_idle_and_batched_changes
    assert_empty Maintenance.pending(@pin, @rows)
    @rows['blood']['v1.2.3'] = @rows['blood'].values.first.merge('id' => 99, 'tag_name' => 'v1.2.3')
    @rows['bloodshot']['v2.0.0'] = @rows['bloodshot'].values.first.merge('id' => 100, 'tag_name' => 'v2.0.0')
    batch = Maintenance.pending(@pin, @rows)
    assert_equal %w[blood bloodshot], batch.keys
    Dir.mktmpdir do |dir|
      calls = 0
      2.times do |index|
        status = Maintenance.prepare(dir, batch) do |path|
          calls += 1
          File.write(File.join(path, 'draft.md'), 'pending human review')
        end
        assert_equal index.zero?, status[:wakeAgent]
        assert File.file?(File.join(status.fetch(:path), 'draft.md'))
      end
      assert_equal 1, calls
      @rows['blood']['v1.2.3']['id'] = 101
      assert Maintenance.prepare(dir, Maintenance.pending(@pin, @rows)) { |p| File.write("#{p}/draft.md", 'new') }[:wakeAgent]
    end
  end

  def test_changed_or_missing_reviewed_assets_never_start_a_trial
    @rows['blood'].values.first['id'] += 1
    assert_raises(Watch::Invalid) { Maintenance.pending(@pin, @rows) }
    @rows['blood'].clear
    assert_raises(Watch::Invalid) { Maintenance.pending(@pin, @rows) }
  end

  def test_crashed_trial_is_retried_without_overwriting_a_draft
    Dir.mktmpdir do |dir|
      batch = { 'blood' => { 'v1.0.1' => [1, 'a' * 64] } }
      assert_raises(IOError) { Maintenance.prepare(dir, batch) { raise IOError } }
      result = Maintenance.prepare(dir, batch) { |p| File.write("#{p}/draft.md", 'retry') }
      assert result[:wakeAgent]
      assert_equal 'retry', File.read("#{result[:path]}/draft.md")
    end
  end

  def test_only_a_current_scheduled_failure_requests_work
    head = 'a' * 40
    repo = { 'id' => 1509552706, 'full_name' => 'willbohn/blood-lang-skill' }
    run = { 'event' => 'schedule', 'head_branch' => 'main', 'head_sha' => head,
            'repository' => repo, 'head_repository' => repo, 'created_at' => Time.now.utc.iso8601,
            'status' => 'completed', 'path' => '.github/workflows/guide.yml', 'conclusion' => 'failure' }
    assert Maintenance.trigger?(run, head)
    assert_raises(Watch::Invalid) { Maintenance.trigger?(run.merge('created_at' => (Time.now - 43_201).utc.iso8601), head) }
    assert_raises(Watch::Invalid) { Maintenance.trigger?(run, 'b' * 40) }
    refute Maintenance.trigger?(run.merge('conclusion' => 'success'), head)
    %w[event head_branch head_sha repository head_repository created_at path conclusion].each do |field|
      assert_raises(Watch::Invalid) { Maintenance.trigger?(run.merge(field => nil), head) }
    end
  end

  def test_rejects_downgrade_and_unlisted_latest
    blood, shot = @rows.values.map { |rows| rows.keys.first }
    assert_equal shot, Maintenance.targets(@pin, @rows, blood, shot)['bloodshot']
    @rows['bloodshot']['v9.0.0'] = {}
    assert_raises(Watch::Invalid) { Maintenance.targets(@pin, @rows, blood, shot) }
    @rows['bloodshot'].delete('v9.0.0')
    assert_raises(Watch::Invalid) { Maintenance.targets(@pin, @rows, 'v0.0.1', 'v0.1.1') }
    @rows['blood']['v0.0.1'] = @rows['blood'].values.first.merge('tag_name' => 'v0.0.1')
    assert_raises(Watch::Invalid) { Maintenance.targets(@pin, @rows, 'v0.0.1', 'v0.1.1') }
  end

  def test_trial_proposes_replay_changes_only_in_the_review_copy
    version = @pin['compiler'].split[1]
    compiler = 'blood 9.9.9 (#abcdef12, store vintage #12345678)'
    Dir.mktmpdir do |dir|
      FileUtils.cp_r('examples', dir)
      original = File.read('examples/hello/package.blood')
      Maintenance.propose(dir, @pin, compiler, 'b' * 64)
      assert_equal original, File.read('examples/hello/package.blood')
      assert_includes File.read("#{dir}/examples/hello/package.blood"), 'toolchain: "9.9.9"'
      %w[hello language].each do |task|
        text = File.read("#{dir}/examples/#{task}/README.md")
        assert_includes text, compiler
        assert_includes text, 'b' * 64
        refute_includes text, "blood-#{version}-linux"
      end
    end
  end

  def test_bad_checksum_or_wrong_filename_never_reaches_extraction
    sha = 'a' * 64
    assert Maintenance.checksum?("#{sha}  file.gz\n", 'file.gz', sha)
    refute Maintenance.checksum?("#{sha}  other.gz\n", 'file.gz', sha)
    refute Maintenance.checksum?("#{sha}  file.gz\n" * 2, 'file.gz', sha)
    refute Maintenance.checksum?("#{sha}  file.gz\n", 'file.gz', 'b' * 64)
  end

  def test_draft_keeps_partial_evidence_without_accepting_a_failed_build
    Dir.mktmpdir do |dir|
      report = { 'hello' => [true, 'ok'], 'source' => [false, "failed\n::warning::unsafe"] }
      Maintenance.draft(dir, { 'blood' => 'v1.0.0', 'bloodshot' => 'v2.0.0' }, report)
      draft = File.read("#{dir}/draft.md")
      assert_includes draft, 'hello: passed'
      assert_includes draft, 'source: blocked'
      refute_includes draft, 'unsafe'
      refute_includes draft, 'ready for publication'
      assert_includes File.read("#{dir}/results.json"), 'failed'
    end
  end

  def test_sync_checks_content_not_just_a_successful_job
    Dir.mktmpdir do |dir|
      FileUtils.cp_r(%w[SKILL.md references], dir)
      assert Maintenance.synced?(dir)
      File.write("#{dir}/SKILL.md", 'local edits')
      refute Maintenance.synced?(dir)
      assert_equal 'local edits', File.read("#{dir}/SKILL.md")
      FileUtils.cp('SKILL.md', dir)
      File.write("#{dir}/references/local.md", 'local lesson')
      refute Maintenance.synced?(dir)
    end
  end

  def test_resume_requires_a_real_outcome_and_private_directory
    Dir.mktmpdir do |dir|
      batch = { 'base' => 'a' * 40 }
      File.chmod(0o755, dir)
      assert_raises(Watch::Invalid) { Maintenance.prepare(dir, batch) { flunk } }
      File.chmod(0o700, dir)
      path = Maintenance.prepare(dir, batch) { |p| File.write("#{p}/draft.md", 'draft') }.fetch(:path)
      refute Maintenance.completed?(path)
      File.write("#{path}/outcome.md", " \n")
      refute Maintenance.completed?(path)
      File.write("#{path}/outcome.md", 'blocked: missing headers')
      assert Maintenance.completed?(path)
      File.write("#{path}/batch.json", '{}')
      assert_raises(Watch::Invalid) { Maintenance.prepare(dir, batch) { flunk } }
    end
  end

  def test_stage_one_identity_still_requires_the_store
    assert_equal '0.0.24', 'blood 0.0.24 (store vintage #e480e909)'[Watch::BUILD, 1]
    assert_equal '0.0.23', 'blood 0.0.23 (#304e45c1, store vintage #ce5d0f30)'[Watch::BUILD, 1]
    refute_match Watch::BUILD, 'blood 0.0.24'
    refute_match Watch::BUILD, 'blood 0.0.24 (store vintage #e480e909) extra'
  end

  def test_gate_prepares_before_wake_resumes_and_stops_after_outcome
    batch = { 'base' => 'a' * 40, 'added' => { 'blood' => {} } }
    calls = 0
    trial = lambda do |dir, *_|
      calls += 1
      File.write("#{dir}/draft.md", 'private draft')
    end
    Dir.mktmpdir do |dir|
      gate = -> { Maintenance.run(dir, @pin, gate: true) }
      Maintenance.stub(:trial, trial) do
        Maintenance.stub(:intake, nil) { refute gate.call[:wakeAgent] }
        assert_empty Dir.children(dir)
        Maintenance.stub(:intake, [batch, @rows]) do
          refute Maintenance.run(dir, @pin).key?(:path)
          assert_empty Dir.children(dir)
          assert_equal 0, calls
          first = gate.call
          assert first[:wakeAgent]
          assert_equal first, gate.call
          path = File.join(dir, first.fetch(:batch))
          assert_equal path, Maintenance.run(dir, @pin).fetch(:path)
          assert_equal 'private draft', File.read("#{path}/draft.md")
          File.write("#{path}/outcome.md", 'verified')
          refute gate.call[:wakeAgent]
          assert_equal 1, calls
        end
        changed = batch.merge('base' => 'b' * 40)
        responses = [[changed, @rows], [batch, @rows]]
        Maintenance.stub(:intake, ->(*, **) { responses.shift }) do
          assert_raises(Watch::Invalid) { gate.call }
          assert_equal 1, Dir.glob("#{dir}/*/draft.md").size
        end
      end
    end
  end

  def test_reviewed_blocked_compiler_does_not_start_another_batch
    row = @rows['blood'].values.first.merge('tag_name' => 'v9.0.0', 'id' => 99)
    @rows['blood']['v9.0.0'] = row
    @pin['blood']['v9.0.0'] = Watch.fingerprint(row)
    latest = ->(path) { @rows.fetch(path.split('/')[1]).values.last }
    Watch.stub(:scan, [%i[current current], @rows]) do
      Maintenance.stub(:api, latest) do
        %w[a b].each { |digit| assert_nil Maintenance.intake(@pin, scheduled: false, head: digit * 40) }
        @pin['blood'].delete('v9.0.0')
        assert_equal ['v9.0.0'], Maintenance.intake(@pin, scheduled: false, head: 'a' * 40).first['added']['blood'].keys
      end
    end
  end

  def test_missing_checksum_does_not_attempt_a_download
    row = @rows['blood'].values.first.merge('assets' => [{ 'name' => 'x', 'digest' => "sha256:#{'b' * 64}" }])
    Maintenance.stub(:get, ->(*, **) { flunk 'unexpected checksum download' }) do
      assert_raises(KeyError) { Maintenance.archive('blood', row, 'x', 'unused') }
    end
  end

  def test_absent_notes_and_missing_media_metadata_preserve_the_compiler_draft
    tags = @rows.transform_values { |rows| rows.keys.first }
    Dir.mktmpdir do |dir|
      Maintenance.stub(:get, ->(url, **) { flunk "unexpected request: #{url}" }) do
        Maintenance.stub(:archive, @pin['linux_x86_64_sha256']) do
          Maintenance.stub(:blood, @pin['compiler']) do
            Maintenance.stub(:probe, [false, 'missing metadata']) do
              Open3.stub(:capture2, ["SKILL.md\0", Struct.new(:success?).new(true)]) do
                Maintenance.trial(dir, @pin, { 'targets' => tags }, @rows)
              end
            end
          end
        end
      end
      assert_includes File.read("#{dir}/draft.md"), 'Pinned compiler identity: passed'
      assert_includes File.read("#{dir}/draft.md"), 'Bloodshot verification: blocked'
    end
  end
end
