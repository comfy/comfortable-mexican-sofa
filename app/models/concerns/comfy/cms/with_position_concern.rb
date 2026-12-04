# frozen_string_literal: true

module Comfy::Cms::WithPositionConcern
  extend ActiveSupport::Concern

  class_methods do
    def set_positions!(sorted_ids)
      sorted_ids.each_with_index do |sorted_id, index|
        where(id: sorted_id).update_all(position: index)
      end
    end
  end
end
