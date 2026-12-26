class Inventory < ApplicationRecord
  belongs_to :location
  belongs_to :ingredient

  has_many :stock_movements, dependent: :restrict_with_error

  validates :ingredient_id, uniqueness: { scope: :location_id }

  validates :quantity, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validate :whole_number_quantity, if: -> { ingredient&.piece? }

  def record_movement!(movement_type:, quantity:, user:, reason:)
    amount = BigDecimal(quantity.to_s, exception: false)

    unless amount&.finite? && amount.positive?
      raise ArgumentError, "Quantity must be a positive number"
    end

    unless amount == amount.round(3)
      raise ArgumentError, "Quantity cannot have more than 3 decimal places"
    end

    with_lock do
      quantity_change = case movement_type.to_s
      when "stock_in"
        amount
      when "stock_out", "wastage"
        -amount
      else
        raise ArgumentError, "Invalid movement type"
      end

      new_balance = self.quantity + quantity_change

      if new_balance.negative?
        raise ArgumentError, "Insufficient stock"
      end

      update!(quantity: new_balance)

      stock_movements.create!(
        movement_type: movement_type,
        quantity_change: quantity_change,
        balance_after: new_balance,
        user: user,
        reason: reason
      )
    end
  end

  private

  def whole_number_quantity
    return if quantity.blank?

    unless quantity.finite? && quantity.frac.zero?
      errors.add(:quantity, "must be a whole number for piece-based ingredients")
    end
  end
end
