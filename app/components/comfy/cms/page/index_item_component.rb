# frozen_string_literal: true

class Comfy::Cms::Page::IndexItemComponent < Comfy::BaseComponent
  with_collection_parameter :tree_node

  haml_template <<~HAML
    .page
      .toggle
        - if @tree_node.children.any?
          - data = { "components--page--index-item_target": "button", action: "click->components--page--index-item#toggle"}
          = button_tag(type: "button", data: data, aria: { expanded: expanded?, controls: dom_id(@page, :children) }) do
            %span.sr-only
              = t(".toggle")
            = helpers.inline_svg_tag("comfy/caret.svg", aria: { hidden: true }, focusable: false)
      .icon
        = helpers.inline_svg_tag("comfy/page.svg")
      .info
        = link_to @page.label, edit_comfy_admin_cms_site_page_path(@site, @page)
        .url
          = link_to @page.url, @page.url, target: "_blank"
      .categories
        = render Comfy::Cms::CategoriesComponent.new(record: @page)
      .links
        - path = new_comfy_admin_cms_site_page_path(@site, parent_id: @page.id)
        = render Comfy::Cms::ButtonComponent.new(t(".add_child_page"), path, type: %i[small secondary])

        - path = edit_comfy_admin_cms_site_page_path(@site, @page)
        = render Comfy::Cms::ButtonComponent.new(t(".edit"), path, type: %i[small secondary])

        - path = comfy_admin_cms_site_page_path(@site, @page)
        - data = { turbo_confirm: t(".are_you_sure") }
        = render Comfy::Cms::ButtonComponent.new(t(".delete"), path, button: true, method: :delete, data: data, type: %i[small secondary danger])

    - if @tree_node.children.any?
      - css_class = expanded?? "" : "hidden"
      .page-children{class: css_class, data: { "components--page--index-item_target": "children" }, id: dom_id(@page, :children)}
        = render Comfy::Cms::Page::IndexItemComponent.with_collection(@tree_node.children)
  HAML

  def initialize(tree_node:)
    @tree_node = tree_node
    @page      = tree_node.item
    @site      = @page.site
  end

  def component_html_options
    {
      data: {
        controller:                              "components--page--index-item",
        "components--page--index-item-id-value": @page.id
      }
    }
  end

  def expanded?
    @page.root? || @page.id.in?(expanded_page_ids)
  end

  def expanded_page_ids
    cookie_data = helpers.cookies[:comfy_cms_expanded_page_ids]
    return [] if cookie_data.blank?

    JSON.parse(cookie_data)
  end
end
