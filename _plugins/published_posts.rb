# frozen_string_literal: true

module Jekyll
  module PublishedPosts
    module_function

    def published?(post)
      return true unless Jekyll.env == "production"

      post.data["published"] != false
    end

    def docs(site)
      site.collections["posts"].docs.select { |post| published?(post) }
    end

    def for_topic(site, slug)
      return [] if slug.nil? || slug.to_s.empty?

      docs(site).select { |post| post.data["topic"] == slug.to_s }
    end
  end
end