class Quote < ApplicationRecord
  validates :name, presence: true

  belongs_to :company

  scope :ordered, -> { order(created_at: :desc) }

  broadcasts_to ->(quote) { [ quote.company, "quotes" ] }, inserts_by: :prepend
end
