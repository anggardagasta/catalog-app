class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error
  
  validates :name, presence: true, length: { maximum: 100 }, uniqueness: true
  validates :publish, inclusion: { in: [true, false] }
  
  scope :published, -> { where(publish: true) }
  scope :unpublished, -> { where(publish: false) }
  
  def published?
    publish
  end
  
  def products_count
    products.count
  end
end