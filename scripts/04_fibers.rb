#!/usr/bin/env ruby
# frozen_string_literal: true

# Generator coroutine yielding Fibonacci numbers on demand
fib = Fiber.new do
  a, b = 0, 1
  loop do
    Fiber.yield a
    a, b = b, a + b
  end
end

10.times { print "#{fib.resume} " }
puts

