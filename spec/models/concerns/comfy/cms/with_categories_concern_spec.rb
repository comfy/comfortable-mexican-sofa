# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::WithCategoriesConcern do
  let(:category) { comfy_cms_categories(:default) }
  let(:record)   { comfy_cms_files(:default) }

  describe "scopes" do
    describe ".for_category" do
      it "filters records by category" do
        expect(Comfy::Cms::File.for_category(category.label).count).to eq(1)
        expect(Comfy::Cms::File.for_category([category.label, "foo"]).count).to eq(1)
        expect(Comfy::Cms::File.for_category("foo").count).to eq(0)
      end

      it "returns all records if categoty list is blank" do
        expect(Comfy::Cms::File.for_category([]).count).to eq(1)
      end
    end
  end

  describe "#category_ids" do
    it "returns list of category ids" do
      expect(record.category_ids).to contain_exactly(category.id)
    end

    it "uses set list" do
      record.category_ids = [999]
      expect(record.category_ids).to contain_exactly(999)
    end
  end

  describe "#sync_categories" do
    it "does nothing if category_ids is not set" do
      expect(record.instance_variable_defined?(:@category_ids)).to be(false)
      expect do
        record.save
      end.not_to change(Comfy::Cms::Categorization, :count)
    end

    context "with new category" do
      let!(:new_category) do
        comfy_cms_sites(:default).categories.create!(
          label:            "New category",
          categorized_type: record.class
        )
      end

      it "creates new categorizations" do
        expect do
          record.update(category_ids: [new_category.id, category.id])
        end.to change(record.categorizations, :count).by(1)
      end

      it "removes deselected categorizations" do
        expect do
          record.update(category_ids: [])
        end.to change(record.categorizations, :count).by(-1)
      end
    end
  end
end
