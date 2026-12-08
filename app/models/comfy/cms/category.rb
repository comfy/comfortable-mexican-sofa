# frozen_string_literal: true

class Comfy::Cms::Category < Comfy::Cms::ApplicationRecord
  self.table_name = "comfy_cms_categories"

  # -- Relationships --------------------------------------------------------
  belongs_to :site

  has_many :categorizations, dependent: :destroy

  # -- Validations ----------------------------------------------------------
  validates :label,
    presence:   true,
    uniqueness: { scope: %i[site_id categorized_type] }

  validates :categorized_type, presence: true

  # -- Scopes ---------------------------------------------------------------
  scope :of_type, ->(type) { where(categorized_type: type) }
end
