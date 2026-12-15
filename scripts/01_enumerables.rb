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
require "prime"
special_primes = Prime
                 .lazy
                 .select { |p| (p**2) % 10 == 9 }
                 .first(5)

p special_primes # => [3, 7, 13, 17, 23]

