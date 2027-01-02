class StockMovement < ApplicationRecord
  belongs_to :inventory
  belongs_to :user, optional: true

  enum :movement_type, {
    stock_in: 0,
    stock_out: 1,
    wastage: 2
  }, validate: true

  validates :reason, presence: true

  validates :quantity_change, presence: true, numericality: {
    other_than: 0,
    greater_than_or_equal_to: -999_999_999.999,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :balance_after, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :quantity_change, :balance_after,
          whole_number: true,
          if: -> { inventory&.ingredient&.piece? }

  validate :quantity_change_matches_movement_type

  private

  def quantity_change_matches_movement_type
    return if quantity_change.blank?

    if stock_in? && !quantity_change.positive?
      errors.add(:quantity_change, "must be positive for stock in")
    elsif (stock_out? || wastage?) && !quantity_change.negative?
      errors.add(:quantity_change, "must be negative for stock out or wastage")
    end
  end
end
