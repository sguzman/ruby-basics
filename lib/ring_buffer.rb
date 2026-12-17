# frozen_string_literal: true

class RingBuffer
  include Enumerable

  attr_reader :capacity, :size

  def initialize(capacity)
    raise ArgumentError, "capacity must be positive" unless capacity.positive?

    @capacity = capacity
    @buffer = Array.new(capacity)
    @head = 0
    @size = 0
  end

  def push(value)
    idx = (@head + @size) % @capacity
    @buffer[idx] = value
    if @size < @capacity
      @size += 1
    else
      @head = (@head + 1) % @capacity
    end
    self
  end
  alias << push

  def each
    return enum_for(:each) unless block_given?

    @size.times do |i|
      yield @buffer[(@head + i) % @capacity]
    end
  end
end

