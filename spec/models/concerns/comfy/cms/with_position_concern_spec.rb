# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::WithPositionConcern do
  describe ".set_positions!" do
    it "assigns positions in order how ids came in" do
      page_a = comfy_cms_pages(:page_a)
      page_b = comfy_cms_pages(:page_b)

      Comfy::Cms::Page.update_all(position: 99)

      Comfy::Cms::Page.set_positions!([page_a.id, page_b.id])

      expect(page_a.position).to eq(0)
      expect(page_b.position).to eq(1)
    end
  end
end
