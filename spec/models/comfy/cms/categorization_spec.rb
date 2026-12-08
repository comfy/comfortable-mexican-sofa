# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::Categorization do
  let(:category) { comfy_cms_categories(:default) }

  describe ".create" do
    it "creates categorization" do
      categorization = category.categorizations.create(
        categorized: comfy_cms_pages(:default)
      )
      expect(categorization).to be_persisted
    end
  end

  describe "validations" do
    it "has unique category per categorized record" do
      categorization = comfy_cms_categorizations(:default)
      new_categorization = categorization.category.categorizations.new(
        categorized: categorization.categorized
      )
      expect(new_categorization).not_to be_valid
      expect(new_categorization.errors[:category_id]).to include("has already been taken")
    end
  end
end
