# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/ring_buffer"

class RingBufferTest < Minitest::Test
  def test_overwrites_oldest_when_full
    rb = RingBuffer.new(3)
    (1..5).each { |n| rb << n }

    assert_equal [3, 4, 5], rb.to_a
    assert_equal 12, rb.sum # Free from `include Enumerable`
  end

  def test_rejects_non_positive_capacity
    assert_raises(ArgumentError) { RingBuffer.new(0) }
  end
end

