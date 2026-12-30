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
  "url" => "http://localhost:4000",
  "baseurl" => ""
)
config["environment"] = "production"

site = Jekyll::Site.new(config)
site.read

failures = []
site.posts.docs.each do |doc|
  next unless doc.data["published"] == false

  output = doc.destination(site.dest)
  next unless File.exist?(output)

  failures << "#{doc.path} -> #{output}"
end

if failures.any?
  warn "Unpublished posts found in production build:"
  failures.each { |line| warn "  #{line}" }
  exit 1
end

puts "All posts with published: false are omitted from the production build."