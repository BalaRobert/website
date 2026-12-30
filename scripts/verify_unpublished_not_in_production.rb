#!/usr/bin/env ruby
# frozen_string_literal: true

require "jekyll"

dest = File.expand_path("_site_production", Dir.pwd)
unless Dir.exist?(dest)
  warn "Production output not found at #{dest}"
  exit 1
end

config = Jekyll.configuration(
  "source" => Dir.pwd,
  "destination" => dest,
  "unpublished" => true,
  "future" => true
)
config["environment"] = "production"

site = Jekyll::Site.new(config)
site.read

unpublished = site.posts.docs.select { |doc| doc.data["published"] == false }
checked = unpublished.size

if checked.zero?
  puts "Checked 0 unpublished posts (none in _posts/ with published: false)."
  exit 0
end

failures = []
unpublished.each do |doc|
  output = doc.destination(site.dest)
  next unless File.exist?(output)

  failures << "#{doc.path} -> #{output}"
end

if failures.any?
  warn "Checked #{checked} unpublished post(s); #{failures.size} present in production output:"
  failures.each { |line| warn "  #{line}" }
  exit 1
end

puts "Checked #{checked} unpublished post(s); all are omitted from the production build."