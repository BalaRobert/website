# frozen_string_literal: true

module Jekyll
  module PostImages
    KNOWN_TOPICS = %w[
      data-and-automation
      systems-and-architecture
      organization
      ideas
    ].freeze

    module_function

    def fetch(post, key)
      return post.data[key] if post.respond_to?(:data)
      return post[key] if post.respond_to?(:[])
      return post[key] if post.is_a?(Hash)

      nil
    end

    def topic_slug(post)
      fetch(post, "topic").to_s
    end

    def topic_known?(slug)
      !slug.empty? && KNOWN_TOPICS.include?(slug)
    end

    def topic_hero_base(slug)
      topic_known?(slug) ? "topics/#{slug}-hero" : "hero"
    end

    def topic_card_base(slug)
      topic_known?(slug) ? "topics/#{slug}" : "hero"
    end

    def image_base(post, role)
      slug = topic_slug(post)

      case role.to_s
      when "hero"
        hero_val = fetch(post, "hero").to_s.strip
        return hero_val unless hero_val.empty?

        topic_hero_base(slug)
      when "cover", "article"
        cover_val = fetch(post, "cover").to_s.strip
        return cover_val unless cover_val.empty?

        "article-cover"
      when "card"
        %w[card card_image].each do |key|
          val = fetch(post, key).to_s.strip
          return val unless val.empty?
        end
        topic_card_base(slug)
      when "og"
        og_val = fetch(post, "og_image").to_s.strip
        return og_val.sub(%r{\A/}, "") unless og_val.empty?

        topic_known?(slug) ? "topics/#{slug}-og" : "og"
      else
        topic_card_base(slug)
      end
    end
  end

  module PostImageFilters
    def post_image_base(post, role = "card")
      Jekyll::PostImages.image_base(post, role)
    end

    def read_label(format)
      case format.to_s.strip
      when "Essay"
        "Read the essay"
      when "Note"
        "Read the note"
      when "Annual letter"
        "Read the letter"
      else
        "Read more"
      end
    end

    def read_full_label(format)
      case format.to_s.strip
      when "Essay"
        "Read the full essay"
      when "Note"
        "Read the full note"
      when "Annual letter"
        "Read the full letter"
      else
        "Read more"
      end
    end
  end
end

Liquid::Template.register_filter(Jekyll::PostImageFilters)