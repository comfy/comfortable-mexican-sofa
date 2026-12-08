# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comfy::Cms::Page::IndexItemComponent do
  let(:root_page)    { comfy_cms_pages(:default) }
  let(:page_a)       { comfy_cms_pages(:page_a) }
  let(:page_a_child) { comfy_cms_pages(:page_a_child) }
  let(:component)    { described_class.new(tree_node: Comfy::Cms::Page.tree.first) }

  describe "#call" do
    it "renders root component" do
      render_inline(component)

      expect(page).to have_tag("comfy--cms--page--index-item-component", with: {
        "data-controller":                            "components--page--index-item",
        "data-components--page--index-item-id-value": root_page.id
      }) do
        with_tag("button", with: {
          "data-components--page--index-item-target": "button",
          "data-action":                              "click->components--page--index-item#toggle",
          "aria-expanded":                            "true",
          "aria-controls":                            "children_comfy_cms_page_#{root_page.id}"
        })
        with_tag(".page-children", with: {
          id:                                         "children_comfy_cms_page_#{root_page.id}",
          "data-components--page--index-item-target": "children"
        })
      end
    end

    it "renders with collapsed children" do
      render_inline(component)

      expect(page).to have_tag("comfy--cms--page--index-item-component", with: {
        "data-components--page--index-item-id-value": page_a.id
      }) do
        with_tag("button", with: {
          "aria-expanded": "false",
          "aria-controls": "children_comfy_cms_page_#{page_a.id}"
        })
        with_tag(".page-children", with: {
          id:    "children_comfy_cms_page_#{page_a.id}",
          class: "hidden"
        })
      end
    end

    it "renders with expanded children" do
      vc_test_controller.request.cookies[:comfy_cms_expanded_page_ids] = [page_a.id].to_json

      render_inline(component)

      expect(page).to have_tag("comfy--cms--page--index-item-component", with: {
        "data-components--page--index-item-id-value": page_a.id
      }) do
        with_tag("button", with: {
          "aria-expanded": "true",
          "aria-controls": "children_comfy_cms_page_#{page_a.id}"
        })
        with_tag(".page-children", with: {
          id: "children_comfy_cms_page_#{page_a.id}"
        }, without: {
          class: "hidden"
        })
      end
    end

    it "renders with sortable things" do
      render_inline(described_class.with_collection(Comfy::Cms::Page.tree))

      expect(page).to have_tag(".page-children", with: {
        "data-controller": "sortable"
      }) do
        with_tag("comfy--cms--page--index-item-component", with: {
          "data-components--page--index-item-id-value": page_a.id,
          "data-sortable-id":                           page_a.id,
          "data-sort-path":                             sort_comfy_admin_cms_site_pages_path(page_a.site)
        })
      end
    end
  end
end
