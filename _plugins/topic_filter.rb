module Jekyll
  module TopicFilter
    def topic_title(slug)
      return slug if slug.nil? || slug.to_s.empty?

      topics = @context.registers[:site].data["topics"] || []
      topic = topics.find { |t| t["slug"] == slug.to_s }
      topic ? topic["title"] : slug
    end
  end
end

Liquid::Template.register_filter(Jekyll::TopicFilter)