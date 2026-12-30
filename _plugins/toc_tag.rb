# frozen_string_literal: true

module Jekyll
  class TocBlock < Liquid::Block
    def render(context)
      page = context.registers[:page]
      raw = page["content"].to_s
      items = []
      raw.each_line do |line|
        next unless line.match?(/\A##\s+/)

        title = line.sub(/\A##\s+/, "").strip
        anchor = Jekyll::Utils.slugify(title, mode: "pretty", cased: false)
        items << { "title" => title, "anchor" => anchor }
      end
      context.stack do
        context["toc_items"] = items
        super
      end
    end
  end
end

Liquid::Template.register_tag("toc", Jekyll::TocBlock)