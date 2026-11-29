# frozen_string_literal: true

site = Comfy::Cms::Site.create!(
  label:    "Example Site",
  hostname: "localhost"
)

layout = site.layouts.create!(
  label:      "Example Layout",
  identifier: "example",
  content:    "{{ cms:wysiwyg:content }}"
)

root_page = site.pages.create!(
  label:                "Root Page",
  layout:               layout,
  fragments_attributes: [
    {
      identifier: "content",
      tag:        "wysiwyg_tag",
      content:    "Lorem Ipsum"
    }
  ]
)

page_ids = []
100.times do |i|
  page = site.pages.create!(
    label:     "Page #{i}",
    slug:      "page-#{i}",
    layout:    layout,
    parent_id: [[root_page.id], page_ids].sample.sample
  )
  page_ids << page.id
end
