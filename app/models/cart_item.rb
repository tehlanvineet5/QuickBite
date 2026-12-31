class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :meal

  has_many :cart_item_extras, dependent: :destroy

  validates :quantity, numericality: {
    only_integer: true,
    greater_than: 0
  }

  def total_price
    meal.selling_price * quantity +
      cart_item_extras.sum(&:total_price)
  end
end
