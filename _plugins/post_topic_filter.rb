# frozen_string_literal: true

module Jekyll
  module PostTopicFilter
    def posts_for_topic(slug)
      Jekyll::PublishedPosts.for_topic(@context.registers[:site], slug)
    end

    def topic_has_posts(slug)
      posts_for_topic(slug).any?
    end
  end
end

Liquid::Template.register_filter(Jekyll::PostTopicFilter)