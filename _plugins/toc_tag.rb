# frozen_string_literal: true

require "nokogiri"

module Jekyll
  class TocBlock < Liquid::Block
    def render(context)
      site = context.registers[:site]
      page = context.registers[:page]
      markdown = page.is_a?(Jekyll::Convertible) ? page.content.to_s : page["content"].to_s
      items = []
      unless markdown.strip.empty?
        converter = site.find_converter_instance(Jekyll::Converters::Markdown)
        html = converter.convert(markdown)
        doc = Nokogiri::HTML.fragment(html)
        doc.css("h2[id]").each do |heading|
          anchor = heading["id"].to_s
          next if anchor.empty?

          title = heading.text.gsub(/\s+/, " ").strip
          items << { "title" => title, "anchor" => anchor }
        end
      end
      context.stack do
        context["toc_items"] = items
        super
      end
    end
  end
end

Liquid::Template.register_tag("toc", Jekyll::TocBlock)