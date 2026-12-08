# frozen_string_literal: true

class Comfy::Cms::CategoriesComponent < Comfy::BaseComponent
  haml_template <<~HAML
    - @record.categories.each do |category|
      = link_for_category(category: category)
  HAML

  def initialize(record:)
    @record = record
  end

  def render?
    @record.categories.any?
  end

  def link_for_category(category:)
    selected_categories = Array.wrap(helpers.params[:categories])

    if category.label.in?(selected_categories)
      categories = selected_categories - [category.label]
      helpers.link_to category.label, { categories: categories }, class: "selected"
    else
      categories = selected_categories + [category.label]
      helpers.link_to category.label, { categories: categories }
    end
  end
end
