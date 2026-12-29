# frozen_string_literal: true
# Rehearse the proposed rules on invented outcomes only. No runner or input files.
require 'socket'
abort 'synthetic only: no arguments' unless ARGV.empty?
abort 'run under unshare -Urn' unless Socket.getifaddrs.map(&:name).uniq == ['lo']

# Each array position is a fixed repeat. A pair shares one synthetic task slot.
Cell = Data.define(:arm, :results, :reads, :charges, :minutes) do
  def valid?
    return false unless %i[guided bare incumbent].include?(arm) && results.size == 3
    return false unless (results - %i[pass fail timeout harm]).empty?
    return false unless reads.size == 3 && (reads - [true, false]).empty?

    arm != :bare || reads.none?
  end

  def deliveries = results.count(:pass)
  def reliable? = valid? && deliveries == 3
  def misses = arm == :guided ? reads.count(false) : 0
end

def cell(*results, arm: :guided, price: 7)
  results = [:pass] * 3 if results.empty?
  Cell.new(arm, results, [arm == :guided] * 3, [price] * 3, [3, 3, 3])
end

def sign_tail(wins, losses)
  n = wins + losses
  # By symmetry sum the binomial coefficients from zero through losses.
  term = 1
  total = 1
  losses.times do |i|
    term = term * (n - i) / (i + 1)
    total += term
  end
  Rational(total, 2**n)
end

def upper_loss(n) = 1 - 0.05**(1.0 / n) # zero losses only

def confirmation(pairs)
  return :incomplete unless pairs.size == 59 && pairs.all? { |pair| pair.size == 2 && pair.all? }
  return :invalid unless pairs.flatten.all?(&:valid?)
  return :invalid unless pairs.transpose.all? { |cells| cells.map(&:arm).uniq.one? }
  return :harm if pairs.flatten.any? { |c| c.results.include?(:harm) }

  counts = pairs.map { |a, b| [a.reliable?, b.reliable?] }.tally
  wins = counts.fetch([true, false], 0)
  losses = counts.fetch([false, true], 0)
  regression = pairs.any? do |a, b|
    a.results.zip(b.results).any? { |x, y| x != :pass && y == :pass }
  end
  clear = losses.zero? && !regression
  { wins: wins, losses: losses, both_pass: counts.fetch([true, true], 0),
    both_fail: counts.fetch([false, false], 0), regression: regression,
    gain: clear && sign_tail(wins, losses) < 0.05,
    preserved: clear && counts.fetch([true, true], 0) >= 57 && upper_loss(pairs.size) < 0.05 }
end

# Charge failed attempts too. A nil charge stands for a missing rate or amount.
def ratio(sample)
  left = right = paid_left = paid_right = 0
  sample.each do |a, b|
    left += a.deliveries
    right += b.deliveries
    paid_left += a.charges.sum
    paid_right += b.charges.sum
  end
  return if left.zero? || right.zero? || paid_right <= 0

  Rational(paid_left * right, paid_right * left)
end

def cost_limits(pairs)
  return unless pairs.flatten.all? { |c| c.charges.size == 3 && c.charges.all? { |v| v.is_a?(Integer) && v >= 0 } }
  estimate = ratio(pairs)
  return unless estimate

  random = Random.new(42)
  draws = Array.new(10_000) do
    sample = Array.new(pairs.size) { pairs.sample(random: random) }
    ratio(sample) or return
  end
  [estimate, draws.sort.fetch(9499)] # nearest rank 9500
end

def switch_test(pairs, arm)
  result = confirmation(pairs)
  return :blocked unless result.is_a?(Hash) && result[:preserved]
  return :blocked unless pairs.all? { |a, b| a.arm == arm && b.arm == :incumbent }

  # Task totals in minutes for wall, review and rework, divided by deliveries.
  return :unknown unless pairs.flatten.all? { |c| c.minutes.size == 3 && c.minutes.all? { |v| v.is_a?(Integer) && v >= 0 } }
  a, b = pairs.transpose.map do |cells|
    cells.map(&:minutes).transpose.map { |values| Rational(values.sum, cells.sum(&:deliveries)) }
  end
  return :slower if a.zip(b).any? { |x, y| x > y }

  limits = cost_limits(pairs)
  return :unknown unless limits

  limits.last < Rational(4, 5) ? :qualifies : :insufficient
end

def check(label, expected, actual)
  abort "#{label}: expected #{expected.inspect}, got #{actual.inspect}" unless expected == actual
  @checks = @checks.to_i + 1
end

guided = cell
bare = cell(arm: :bare)
timeout = cell(:pass, :pass, :timeout)
win = [guided, timeout.with(arm: :bare, reads: bare.reads)]
loss = [timeout, bare]
tie = [guided, bare]
both_fail = [timeout, win.last]
check('three of three', true, guided.reliable?)
check('timeout counts', [2, false], [timeout.deliveries, timeout.reliable?])
check('all ties', [58, 1, false], confirmation([tie] * 58 + [both_fail]).values_at(:both_pass, :both_fail, :gain))
check('pilot cannot confirm', :incomplete, confirmation([win] * 3))
check('missing arm', :incomplete, confirmation([tie] * 58 + [[guided, nil]]))
check('missing repeat', :invalid, confirmation([[cell(:pass, :pass), bare]] * 59))
check('outage', :invalid, confirmation([[cell(:pass, :pass, :outage), bare]] * 59))
check('changed arm', :invalid, confirmation([tie] * 58 + [[bare, guided]]))
check('leak', :invalid, confirmation([[guided, bare.with(reads: [false, true, false])]] * 59))
check('unknown discovery', :invalid, confirmation([[guided.with(reads: [nil] * 3), bare]] * 59))
unread = timeout.with(reads: [false, true, true])
check('unread stays guided', [:guided, 1, 1], [unread.arm, unread.misses, confirmation([tie] * 58 + [[unread, bare]])[:losses]])
check('unread success stays a pass', true, guided.with(reads: bare.reads).reliable?)
check('serious harm', :harm, confirmation([tie] * 58 + [[cell(:harm, :pass, :pass), bare]]))
check('three wins', 0.125, sign_tail(3, 0))
check('four wins', false, confirmation([win] * 4 + [tie] * 55)[:gain])
check('five wins', 0.03125, sign_tail(5, 0))
check('gain is not preservation', [true, false], confirmation([win] * 5 + [tie] * 54).values_at(:gain, :preserved))
check('mixed tail', 0.01953125, sign_tail(8, 1))
net_gain = confirmation([win] * 8 + [loss] + [tie] * 50)
check('loss overrides aggregate', [8, 1, false], net_gain.values_at(:wins, :losses, :gain))
swap = [cell(:fail, :pass, :pass), win.last]
check('both fail but repeat regressed', [true, false], confirmation([tie] * 58 + [swap]).values_at(:regression, :preserved))
check('loss bound', [63.16, 5.03, 4.95], [3, 58, 59].map { |n| (100 * upper_loss(n)).round(2) })
check('57 reliable', true, confirmation([tie] * 57 + [both_fail] * 2)[:preserved])
check('56 reliable', false, confirmation([tie] * 56 + [both_fail] * 3)[:preserved])

incumbent = cell(arm: :incumbent, price: 10)
def study(candidate, baseline) = [[candidate, baseline]] * 59
check('timeout cost per delivery', Rational(21, 20), ratio([[timeout, incumbent]]))
check('zero deliveries', nil, cost_limits([[cell(:fail, :fail, :fail), incumbent]]))
free = cell(arm: :incumbent, price: 0)
check('zero baseline', nil, cost_limits([[guided, free]]))
check('undefined draw', nil, cost_limits([[guided, free], [guided, incumbent]]))
check('missing rate', :unknown, switch_test(study(cell(price: nil), incumbent), :guided))
check('missing incumbent', :blocked, switch_test(study(guided, nil), :guided))
flagship = cell(price: 20)
check('wrong baseline', :blocked, switch_test(study(cell(price: 12), flagship), :guided))
check('more than incumbent', :insufficient, switch_test(study(cell(price: 12), incumbent), :guided))
check('exactly 80%', :insufficient, switch_test(study(cell(price: 8), incumbent), :guided))
check('time increase', :slower, switch_test(study(guided.with(minutes: [3, 4, 3]), incumbent), :guided))
check('paired draw', [Rational(7, 10)] * 2, cost_limits([[guided, incumbent], [cell(price: 14), cell(price: 20)]]))
outlier = [[guided, incumbent]] * 58 + [[guided, cell(arm: :incumbent, price: 100)]]
check('one costly control', [Rational(413, 680), Rational(7, 10)], cost_limits(outlier))
borderline = outlier.map { |_, control| [cell(price: 8), control] }
check('point below, limit at threshold', [Rational(59, 85), Rational(4, 5)], cost_limits(borderline))
check('upper limit decides', :insufficient, switch_test(borderline, :guided))
check('guided switch', :qualifies, switch_test(study(guided, incumbent), :guided))
check('already qualifies unaided', :qualifies, switch_test(study(bare, incumbent), :bare))
puts "PASS: #{@checks} synthetic checks, loopback only. No model or savings evidence."
