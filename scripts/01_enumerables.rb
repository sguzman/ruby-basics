#!/usr/bin/env ruby
# frozen_string_literal: true

words = %w[nix ruby rust lean nix ruby nix]

# Tally frequencies, sort descending, and format
counts = words
         .tally
         .sort_by { |_word, count| -count }
         .map { |word, count| "#{word}: #{count}" }

puts counts.join(", ")

# Lazy infinite sequence: first 5 primes whose square ends in 9
primes = Enumerator.new do |yielder|
  n = 2
  loop do
    is_prime = (2..Integer.sqrt(n)).none? { |d| (n % d).zero? }
    yielder << n if is_prime
    n += 1
  end
end

special_primes = primes
                 .lazy
                 .select { |p| (p**2) % 10 == 9 }
                 .first(5)

p special_primes # => [3, 7, 13, 17, 23]

