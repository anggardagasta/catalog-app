class Product < ApplicationRecord
  belongs_to :category
  
  validates :name, presence: true, length: { maximum: 100 }
  validates :publish, inclusion: { in: [true, false] }
  
  scope :published, -> { where(publish: true) }
  scope :unpublished, -> { where(publish: false) }
  
  def published?
    publish
  end
end