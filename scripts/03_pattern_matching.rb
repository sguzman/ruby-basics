#!/usr/bin/env ruby
# frozen_string_literal: true

events = [
  { type: :packet, src: "10.0.0.1", payload: [0x45, 0x00, 64] },
  { type: :packet, src: "10.0.0.2", payload: [0xFF, 0x01] },
  { type: :disconnect, src: "10.0.0.1", reason: :timeout }
]

events.each do |event|
  case event
  in { type: :packet, src:, payload: [0x45, _, len] } if len > 32
    puts "Valid IPv4 packet from #{src} (len=#{len})"
  in { type: :packet, src:, payload: [first, *rest] }
    puts "Other packet from #{src}: header=#{first}, extra=#{rest.size} bytes"
  in { type: :disconnect, src:, reason: }
    puts "Peer #{src} disconnected (#{reason})"
  end
end

