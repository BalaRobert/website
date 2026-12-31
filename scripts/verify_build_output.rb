#!/usr/bin/env ruby
# frozen_string_literal: true

require "nokogiri"
require "uri"
require "json"
require "yaml"

SITE_ORIGIN = "https://balaresearch.com"
SITE_HOST = "balaresearch.com"

dirs = ARGV
if dirs.empty?
  warn "Usage: #{$PROGRAM_NAME} _site [_site_production ...]"
  exit 2
end

errors = []

def valid_site_url?(url)
  return false if url.nil? || url.strip.empty?

  uri = URI.parse(url.strip)
  uri.scheme == "https" && uri.host == SITE_HOST
rescue URI::InvalidURIError
  false
end

def check_site_header(rel, html, errors)
  return if rel.match?(%r{\Agoogle[^/]*\.html\z}i)

  doc = Nokogiri::HTML(html)
  count = doc.css("header.site-header").size
  errors << "#{rel}: expected exactly 1 header.site-header, found #{count}" unless count == 1
end

def check_head_urls(rel, html, errors)
  return if rel.match?(%r{\Agoogle[^/]*\.html\z}i)

  doc = Nokogiri::HTML(html)
  head = doc.at("head")
  return if head.nil?

  canonical = head.at('link[rel="canonical"]')
  og_url = head.at('meta[property="og:url"]')

  return if canonical.nil? && og_url.nil?

  if canonical
    href = canonical["href"]
    errors << "#{rel}: canonical href #{href.inspect} must be https://#{SITE_HOST}" unless valid_site_url?(href)
  end

  if og_url
    content = og_url["content"]
    errors << "#{rel}: og:url #{content.inspect} must be https://#{SITE_HOST}" unless valid_site_url?(content)
  end
end

def check_sitemap(rel, xml, errors)
  doc = Nokogiri::XML(xml) { |cfg| cfg.strict.nonet }
  doc.xpath("//*[local-name()='loc']").each do |loc|
    text = loc.text.strip
    errors << "#{rel}: <loc> #{text.inspect} must use https://#{SITE_HOST}" unless valid_site_url?(text)
  end
rescue Nokogiri::XML::SyntaxError => e
  errors << "#{rel}: invalid XML (#{e.message})"
end

def check_feed(rel, xml, errors)
  doc = Nokogiri::XML(xml) { |cfg| cfg.strict.nonet }
  doc.xpath("//*[local-name()='link'][@href]").each do |link|
    href = link["href"]
    errors << "#{rel}: feed <link href> #{href.inspect} must use https://#{SITE_HOST}" unless valid_site_url?(href)
  end
rescue Nokogiri::XML::SyntaxError => e
  errors << "#{rel}: invalid XML (#{e.message})"
end

def check_robots(rel, text, errors)
  lines = text.each_line.map(&:strip).reject(&:empty?)
  sitemap_lines = lines.grep(/\ASitemap:/i)
  if sitemap_lines.empty?
    errors << "#{rel}: missing Sitemap: line"
    return
  end

  sitemap_lines.each do |line|
    url = line.sub(/\ASitemap:\s*/i, "")
    errors << "#{rel}: Sitemap URL #{url.inspect} must use https://#{SITE_HOST}" unless valid_site_url?(url)
  end
end

AUTHOR_ID = "https://balaresearch.com/#robert-bala"
DATA_DIR = File.expand_path("../_data", __dir__)
SOCIAL_PROFILES = YAML.safe_load(File.read(File.join(DATA_DIR, "social.yml"))).map { |link| link.fetch("url") }
EXPECTED_PROFILES = SOCIAL_PROFILES

def walk_json(value, &block)
  if value.is_a?(Hash)
    yield value
    value.each_value { |v| walk_json(v, &block) }
  elsif value.is_a?(Array)
    value.each { |v| walk_json(v, &block) }
  end
end

def check_author_structured_data(rel, html, errors)
  return if rel.match?(%r{\Agoogle[^/]*\.html\z}i)

  doc = Nokogiri::HTML(html)
  scripts = doc.css('script[type="application/ld+json"]')
  return if rel == "404.html" && scripts.empty?

  people = []
  pages = []
  scripts.each do |script|
    begin
      data = JSON.parse(script.text)
      walk_json(data) do |node|
        people << node if node["@type"] == "Person"
        pages << node if node["@type"] == "ProfilePage"
      end
    rescue JSON::ParserError => e
      errors << "#{rel}: invalid JSON-LD: #{e.message}"
    end
  end

  unless people.size == 1
    errors << "#{rel}: expected exactly 1 Person, found #{people.size}"
    return
  end
  person = people.first
  errors << "#{rel}: unexpected Person @id #{person['@id'].inspect}" unless person["@id"] == AUTHOR_ID
  errors << "#{rel}: unexpected Person sameAs #{person['sameAs'].inspect}" unless person["sameAs"] == EXPECTED_PROFILES
  Array(person["sameAs"]).each do |url|
    errors << "#{rel}: sameAs must not link to windyfarm.pl (#{url.inspect})" if url.to_s.include?("windyfarm.pl")
  end
  unless EXPECTED_PROFILES.uniq == EXPECTED_PROFILES
    errors << "#{rel}: duplicate author profiles"
  end
  if rel == "about/index.html"
    unless pages.size == 1 && pages.first["mainEntity"] == { "@id" => AUTHOR_ID }
      errors << "#{rel}: expected ProfilePage for #{AUTHOR_ID}"
    end
  end
end

dirs.each do |dir|
  unless Dir.exist?(dir)
    errors << "Missing build directory: #{dir}"
    next
  end

  if File.directory?(File.join(dir, "research"))
    errors << "#{dir}: top-level research/ directory must not exist"
  end

  %w[sitemap.xml feed.xml robots.txt].each do |required|
    path = File.join(dir, required)
    errors << "#{dir}: missing #{required}" unless File.file?(path)
  end

  Dir.glob(File.join(dir, "**/*")).each do |path|
    next unless File.file?(path)

    rel = path.sub(%r{\A#{Regexp.escape(dir)}/?}, "")
    case File.extname(path).downcase
    when ".html"
      html = File.read(path, encoding: "UTF-8")
      check_head_urls(rel, html, errors)
      check_site_header(rel, html, errors)
      check_author_structured_data(rel, html, errors)
    when ".xml"
      xml = File.read(path, encoding: "UTF-8")
      case File.basename(path)
      when "sitemap.xml"
        check_sitemap(rel, xml, errors)
      when "feed.xml"
        check_feed(rel, xml, errors)
      end
    when ".txt"
      check_robots(rel, File.read(path, encoding: "UTF-8"), errors) if File.basename(path) == "robots.txt"
    end
  end
end

if errors.any?
  warn "Build output verification failed:"
  errors.each { |line| warn "  #{line}" }
  exit 1
end

puts "Verified #{dirs.join(', ')}: site URLs, single site header per page, sitemap, feed links, and robots.txt use https://#{SITE_HOST}; no top-level research/ directory."