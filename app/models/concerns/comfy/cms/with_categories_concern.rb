# frozen_string_literal: true

module Comfy::Cms::WithCategoriesConcern
  extend ActiveSupport::Concern

  included do
    has_many :categorizations,
      as:         :categorized,
      class_name: "Comfy::Cms::Categorization",
      dependent:  :destroy
    has_many :categories,
      through:    :categorizations,
      class_name: "Comfy::Cms::Category"

    attr_writer :category_ids

    after_save :sync_categories

    scope :for_category, ->(*labels) do
      labels = labels.flatten.compact
      if labels.present?
        distinct
          .joins(:categories)
          .merge(Comfy::Cms::Category.where(label: labels))
      else
        all
      end
    end
  end

  def category_ids
    @category_ids || categories.pluck(:id)
  end

  def sync_categories
    return unless defined?(@category_ids) && @category_ids.is_a?(Array)

    selected_ids =
      Comfy::Cms::Category
        .of_type(self.class.name)
        .where(id: @category_ids)
        .pluck(:id)

    current_ids = categorizations.pluck(:category_id)

    (selected_ids - current_ids).each do |id|
      categorizations.create!(category_id: id)
    end

    if (ids_to_remove = current_ids - selected_ids).any?
      categorizations.where(category_id: ids_to_remove).destroy_all
    end
  end
end
