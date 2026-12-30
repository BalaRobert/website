# frozen_string_literal: true

module Jekyll
  module PostTopicFilter
    def posts_for_topic(slug)
      return [] if slug.nil? || slug.to_s.empty?

      @context.registers[:site].collections["posts"].docs.select { |post| post.data["topic"] == slug.to_s }
    end

    def topic_has_posts(slug)
      posts_for_topic(slug).any?
    end
  end
end

Liquid::Template.register_filter(Jekyll::PostTopicFilter)