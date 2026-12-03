# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::CategoriesComponent do
  let(:site)      { comfy_cms_sites(:default) }
  let(:record)    { comfy_cms_files(:default) }
  let(:category)  { comfy_cms_categories(:default) }
  let(:component) { described_class.new(record: record) }

  describe "#call" do
    it "renders component" do
      with_request_url(comfy_admin_cms_site_files_path(site)) do
        render_inline(component)
      end

      expect(page).to have_tag("comfy--cms--categories-component") do
        with_tag("a", text: category.label, with: {
          href: comfy_admin_cms_site_files_path(site, categories: [category.label])
        }, without: {
          class: "selected"
        })
      end
    end

    it "renders link for selected category" do
      with_request_url(comfy_admin_cms_site_files_path(site, categories: [category.label])) do
        render_inline(component)
      end

      expect(page).to have_tag("comfy--cms--categories-component") do
        with_tag("a", text: category.label, with: {
          href:  comfy_admin_cms_site_files_path(site, categories: []),
          class: "selected"
        })
      end
    end
  end

  describe "#render?" do
    it "returns false if record has no categorizations" do
      expect(component.render?).to be(true)
      category.destroy
      expect(component.render?).to be(false)
    end
  end
end
