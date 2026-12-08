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
      .icon{class: dragger_class }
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
      - data = { "components--page--index-item_target": "children" }
      - data[:controller] = "sortable" if unfiltered? && @tree_node.children.count > 1
      .page-children{class: css_class, data: data, id: dom_id(@page, :children)}
        = render Comfy::Cms::Page::IndexItemComponent.with_collection(@tree_node.children)
  HAML

  def initialize(tree_node:, tree_node_iteration: nil)
    @tree_node           = tree_node
    @tree_node_iteration = tree_node_iteration
    @page                = tree_node.item
    @site                = @page.site
  end

  def component_html_options
    {
      data: {
        controller:                              "components--page--index-item",
        "components--page--index-item-id-value": @page.id,
        "sortable-id":                           @page.id,
        sort_path:                               sort_comfy_admin_cms_site_pages_path(@site)
      }
    }
  end

  def expanded?
    @page.root? || @page.id.in?(expanded_page_ids)
  end

  # When we filter by categories, tree is not complete, so it makes no sense to re-arrange items
  def unfiltered?
    helpers.params[:categories].nil?
  end

  # We can drag things if there are sibling view components
  def dragger_class
    if unfiltered? && @tree_node_iteration&.size.to_i > 1
      "sortable-handle"
    else
      ""
    end
  end

  def expanded_page_ids
    cookie_data = helpers.cookies[:comfy_cms_expanded_page_ids]
    return [] if cookie_data.blank?

    JSON.parse(cookie_data)
  end
end
