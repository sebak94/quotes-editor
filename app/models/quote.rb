class Quote < ApplicationRecord
  validates :name, presence: true

  belongs_to :company
  has_many :line_item_dates, dependent: :destroy

  scope :ordered, -> { order(created_at: :desc) }

  broadcasts_to ->(quote) { [ quote.company, "quotes" ] }, inserts_by: :prepend
end
