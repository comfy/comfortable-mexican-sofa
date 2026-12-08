# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::Category do
  let(:site)     { comfy_cms_sites(:default) }
  let(:category) { comfy_cms_categories(:default) }

  it_behaves_like "model with valid fixture data"
  it_behaves_like "model with presence validations", :site, :label, :categorized_type

  describe ".create" do
    it "creates record" do
      category = site.categories.create(
        label:            "Test Category",
        categorized_type: "Comfy::Cms::Snippet"
      )
      expect(category).to be_persisted
    end
  end

  describe "scopes" do
    describe ".of_type" do
      it "filters categories by categorized type" do
        expect(described_class.of_type("Comfy::Cms::File").count).to eq(1)
        expect(described_class.of_type("Foo::Bar").count).to eq(0)
      end
    end
  end

  describe "#destroy" do
    it "also removes categorizations" do
      expect do
        category.destroy
      end.to change(described_class, :count).by(-1)
        .and change(Comfy::Cms::Categorization, :count).by(-1)
    end
  end
end
