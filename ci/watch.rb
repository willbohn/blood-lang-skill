# frozen_string_literal: true
# Compare every published release with the reviewed inventory. Never update it here.
require 'date'
require 'digest'
require 'json'
require 'net/http'
require 'timeout'

module Watch
  REPOS = %w[blood bloodshot].freeze
  TAG = /\A[A-Za-z0-9][A-Za-z0-9._+-]{0,127}\z/
  SHA = /\A[0-9a-f]{64}\z/
  BUILD = /\Ablood (\d+\.\d+\.\d+) \((?:#[a-f0-9]{8}, )?store vintage #[a-f0-9]{8}\)\z/
  class Invalid < StandardError; end

  def self.baseline
    data = JSON.parse(File.read('ci/releases.json'))
    REPOS.each do |repo|
      entries = data.fetch(repo)
      raise Invalid unless entries.is_a?(Hash) && !entries.empty?
      entries.each do |tag, pair|
        raise Invalid unless TAG.match?(tag) && pair.is_a?(Array) && pair.size == 2 &&
                             pair.first.is_a?(Integer) && pair.first.positive? && SHA.match?(pair.last)
      end
    end
    snapshots = data.fetch('package_snapshots')
    raise Invalid unless snapshots.is_a?(Hash) && snapshots.all? { |rev, sha| /\A[a-f0-9]{40}\z/.match?(rev) && SHA.match?(sha) }

    version = data.fetch('compiler')[BUILD, 1]
    floor = data.fetch('minimum_checkout_pin')
    raise Invalid unless version && data['blood'].key?("v#{version}") && SHA.match?(data.fetch('linux_x86_64_sha256')) &&
                         floor.match?(/\A\d+\.\d+\.\d+\z/) && Gem::Version.new(floor) <= Gem::Version.new(version)
    data
  rescue StandardError
    abort 'Invalid ci/releases.json: freshness unknown'
  end

  def self.stable?(row)
    raise Invalid unless row.is_a?(Hash) && [true, false].include?(row['draft']) &&
                         [true, false].include?(row['prerelease'])
    return false if row['draft'] || row['prerelease']

    raise Invalid unless row['id'].is_a?(Integer) && row['id'].positive? && TAG.match?(row['tag_name']) &&
                         row['published_at'].is_a?(String) && DateTime.rfc3339(row['published_at'])
    true
  end

  # Ignore asset order and download counts. A replacement with identical bytes has a new ID.
  def self.fingerprint(row)
    raise Invalid unless row['assets'].is_a?(Array)
    assets = row['assets'].map do |asset|
      name, id, digest = asset.values_at('name', 'id', 'digest')
      raise Invalid unless name.is_a?(String) && !name.empty? && id.is_a?(Integer) && id.positive? &&
                           asset['state'] == 'uploaded' && digest.is_a?(String) && digest.start_with?('sha256:') &&
                           SHA.match?(digest.delete_prefix('sha256:'))
      [name, id, digest]
    end
    raise Invalid unless assets.map(&:first).uniq.size == assets.size && assets.map { |a| a[1] }.uniq.size == assets.size
    [row.fetch('id'), Digest::SHA256.hexdigest(JSON.generate(assets.sort))]
  end

  def self.fetch(repo, page, per_page)
    uri = URI("https://api.github.com/repos/anomalyco/#{repo}/releases?per_page=#{per_page}&page=#{page}")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 8, read_timeout: 15) do |http|
      http.max_retries = 0
      http.get(uri.request_uri, 'Accept-Encoding' => 'identity', 'User-Agent' => 'blood-lang-skill')
    end
    raise Invalid if response.content_length && response.content_length != response.body.bytesize
    [response.code, response.body, response['link']]
  end

  # Use Link only as evidence of completeness, never as a request destination.
  def self.last_page(links, page, per_page)
    return page if links.nil?

    pages = {}
    links.split(/,\s*/, -1).each do |link|
      match = link.match(%r{\A<https://api\.github\.com/[^>]+/releases\?per_page=#{per_page}&page=(\d+)>; rel="(next|prev|first|last)"\z})
      raise Invalid unless match && !pages.key?(match[2])
      pages[match[2]] = match[1].to_i
    end
    raise Invalid if pages.empty? || (pages['next'] && pages['next'] != page + 1)
    raise Invalid if pages['last'] && (pages['last'] > page) != pages.key?('next')
    pages['last'] || pages['next'] || page
  end

  def self.check(repo, known, log, per_page, inventory)
    seen = {}
    ids = {}
    clean = true
    page = 1
    promised = 1
    incomplete = false
    loop do
      code, body, links = yield(repo, page)
      unless code == '200'
        log.puts "#{repo}: HTTP #{code}" if /\A\d{3}\z/.match?(code)
        raise Invalid
      end
      rows = JSON.parse(body)
      raise Invalid unless rows.is_a?(Array) && rows.size <= per_page && !(page <= promised && rows.empty?)
      rows.each_with_index do |row, index|
        next unless stable?(row)
        tag = row.fetch('tag_name')
        pair = fingerprint(row)
        raise Invalid if (seen.key?(tag) && seen[tag] != pair) || (ids.key?(pair.first) && ids[pair.first] != tag)
        next if seen.key?(tag)

        seen[tag] = pair
        ids[pair.first] = tag
        inventory[tag] = row
        next if known[tag] == pair

        clean = false
        log.puts "#{repo}: #{known.key?(tag) ? 'changed' : 'outstanding'} #{tag} #{JSON.generate(pair)}"
      rescue Invalid, Date::Error, NoMethodError, TypeError
        log.puts "#{repo}: invalid release or assets on page #{page}, item #{index + 1}"
        incomplete = true
      end
      # Probe past a full page even without Link. A short nonfinal page may omit rows.
      promised = [promised, last_page(links, page, per_page)].max
      incomplete = true if page < promised && rows.size < per_page
      break if rows.size < per_page && page >= promised
      raise Invalid if page >= 50
      page += 1
    end
    missing = known.keys - seen.keys
    log.puts "#{repo}: missing reviewed tags #{missing.join(', ')}" unless missing.empty?
    raise Invalid if incomplete || !missing.empty?
    log.puts "#{repo}: #{seen.size} stable releases, #{clean ? 'metadata matches' : 'review required'}"
    clean ? :current : :pending
  rescue StandardError => e
    log.puts "#{repo}: freshness unknown on page #{page} (#{e.class})"
    :unknown
  end

  def self.scan(data, log = $stdout, per_page: 100, &get)
    rows = {}
    # Bound each lookup separately so a stalled feed cannot consume the whole job.
    states = REPOS.map do |repo|
      rows[repo] = {}
      Timeout.timeout(55) do
        check(repo, data.fetch(repo), log, per_page, rows[repo]) do |name, page|
          get ? get.call(name, page) : fetch(name, page, per_page)
        end
      end
    rescue Timeout::Error
      log.puts "#{repo}: freshness unknown (timeout)"
      :unknown
    end
    [states, rows]
  end

  def self.run(...)
    states, = scan(...)
    states.all?(:current)
  end
end

exit Watch.run(Watch.baseline) if $PROGRAM_NAME == __FILE__
