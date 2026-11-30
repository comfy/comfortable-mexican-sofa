# frozen_string_literal: true

class Comfy::Cms::CategoriesComponent < Comfy::BaseComponent
  haml_template <<~HAML
    - @record.categories.each do |category|
      = url_with_categories(category: category)
  HAML

  def initialize(record:)
    @record = record
  end

  def render?
    @record.categories.any?
  end

  def url_with_categories(category:)
    categories = categories_from_url + [category.label]
    helpers.link_to category.label, { categories: categories.uniq }
  end

  def categories_from_url
    Array.wrap(helpers.params[:categories])
  end
end
