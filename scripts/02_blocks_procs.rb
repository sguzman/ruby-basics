#!/usr/bin/env ruby
# frozen_string_literal: true

# Custom resource-management / timing wrapper using `yield`
def benchmark(label)
  start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  result = yield
  elapsed = (Process.clock_gettime(Process::CLOCK_MONOTONIC) - start) * 1000
  puts format("[%<label>s] %<ms>.2f ms", label: label, ms: elapsed)
  result
end

total = benchmark("sum 1..1_000_000") do
  (1..1_000_000).sum
end

puts "Result: #{total}"

# Lambdas vs Procs (closures)
multiplier = ->(factor) { ->(x) { x * factor } }
triple = multiplier.call(3)
p [1, 2, 3, 4].map(&triple) # => [3, 6, 9, 12]

