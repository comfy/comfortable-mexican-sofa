# frozen_string_literal: true

module HtmlMatcher
  class HaveTag
    def initialize(selector, options = {})
      @selector           = selector
      @with_attributes    = options[:with] || {}
      @without_attributes = options[:without] || {}
      @text               = options[:text]
    end

    def matches?(source, &block)
      @source = source
      @block  = block
      @html   = extract_html(@source)
      @scope  = Nokogiri::HTML.fragment(@html)

      nodes =
        @scope.css(@selector).select do |node|
          matches_attributes?(node) && matches_text?(node)
        end

      return false if nodes.blank?

      if @block
        @block.call(self)
      else
        true
      end
    end

    def failure_message
      "Cannot find match for #{@selector}\nin this HTML:\n#{@html}"
    end

    def to_s
      @scope
    end

  private

    def extract_html(source)
      return source.native.to_html if source.respond_to?(:native)
      return source.body if source.respond_to?(:body)

      source.to_s
    end

    def matches_attributes?(node)
      match =
        lambda do |node, key, expected|
          actual = node[key]
          next false if actual.nil?

          if key == :class
            actual.to_s.split(/\s/).member?(expected)
          else
            actual == expected.to_s
          end
        end

      @with_attributes.all? { |key, expected| match.call(node, key, expected) } &&
        @without_attributes.none? { |key, expected| match.call(node, key, expected) }
    end

    def matches_text?(node)
      return true if @text.blank?

      @text == node.text.strip
    end
  end

  def have_tag(selector, options = {})
    @__html_matcher_scope = HaveTag.new(selector, options)
  end

  def with_tag(selector, options = {})
    parent_scope = @__html_matcher_scope
    expect(parent_scope).to have_tag(selector, options)
    @__html_matcher_scope = parent_scope
  end
end
