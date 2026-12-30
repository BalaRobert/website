#!/usr/bin/env ruby
# frozen_string_literal: true

require "find"

EXPECTED_URL = "https://balaresearch.com"
FORBIDDEN = ["/research/", "localhost"].freeze

dirs = ARGV
if dirs.empty?
  warn "Usage: #{$PROGRAM_NAME} _site [_site_production ...]"
  exit 2
end

errors = []

dirs.each do |dir|
  unless Dir.exist?(dir)
    errors << "Missing build directory: #{dir}"
    next
  end

  Find.find(dir) do |path|
    next unless File.file?(path)

    rel = path.sub(%r{\A#{Regexp.escape(dir)}/?}, "")
    next if rel.start_with?("assets/")

    content = File.read(path, mode: "rb")
    next unless content.force_encoding(Encoding::UTF_8).valid_encoding?

    FORBIDDEN.each do |needle|
      errors << "#{rel} contains #{needle.inspect}" if content.include?(needle)
    end

    next unless rel.end_with?(".html", ".xml", ".txt")

    unless content.include?(EXPECTED_URL)
      errors << "#{rel} does not reference #{EXPECTED_URL}"
    end
  end
end

if errors.any?
  warn "Build output verification failed:"
  errors.each { |line| warn "  #{line}" }
  exit 1
end

puts "Verified #{dirs.join(', ')}: no #{FORBIDDEN.join(', ')}; canonical URLs use #{EXPECTED_URL}."