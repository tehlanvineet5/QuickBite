class StockMovement < ApplicationRecord
  belongs_to :inventory
  belongs_to :user, optional: true

  enum :movement_type, {
    stock_in: 0,
    stock_out: 1,
    wastage: 2
  }, validate: true

  validates :user, :reason, presence: true

  validates :quantity_change, presence: true, numericality: {
    other_than: 0,
    greater_than_or_equal_to: -999_999_999.999,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :balance_after, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validate :quantity_change_matches_movement_type
  validate :whole_number_quantities, if: -> { inventory&.ingredient&.piece? }

  private

  def quantity_change_matches_movement_type
    return if quantity_change.blank?

    if stock_in? && !quantity_change.positive?
      errors.add(:quantity_change, "must be positive for stock in")
    elsif (stock_out? || wastage?) && !quantity_change.negative?
      errors.add(:quantity_change, "must be negative for stock out or wastage")
    end
  end

  def whole_number_quantities
    [ :quantity_change, :balance_after ].each do |attribute|
      value = public_send(attribute)

      next if value.blank?

      unless value.finite? && value.frac.zero?
        errors.add(attribute, "must be a whole number for piece-based ingredients")
      end
    end
  end
end
