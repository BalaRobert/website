# frozen_string_literal: true

module Jekyll
  module TopicSitemap
    def self.apply(site)
      site.pages.each do |page|
        next unless page.data["layout"] == "topic"

        topic = page.data["topic"]
        next if topic.nil? || topic.to_s.empty?

        has_posts = site.collections["posts"].docs.any? { |post| post.data["topic"] == topic }
        unless has_posts
          page.data["sitemap"] = false
          page.data["robots"] = "noindex, follow"
        end
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  Jekyll::TopicSitemap.apply(site)
end