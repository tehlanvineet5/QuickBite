class Inventory < ApplicationRecord
  belongs_to :location
  belongs_to :ingredient

  has_many :stock_movements, dependent: :restrict_with_error

  validates :ingredient_id, uniqueness: { scope: :location_id }

  validates :quantity, presence: true, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 999_999_999.999
  }

  validates :quantity, whole_number: true, if: -> { ingredient&.piece? }

  after_commit :broadcast_customer_menu

  def self.ransackable_attributes(auth_object = nil)
    [ "location_id", "quantity" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "ingredient", "location" ]
  end

  def record_movement!(movement_type:, quantity:, user:, reason:)
    amount = validate_movement_quantity!(quantity)
    quantity_change = signed_quantity(movement_type, amount)

    with_lock do
      new_balance = calculate_new_balance!(quantity_change)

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

  def broadcast_customer_menu
    Turbo::StreamsChannel.broadcast_refresh_to(
      "customer_menu",
      location_id
    )
  end

  def validate_movement_quantity!(quantity)
    amount = BigDecimal(quantity.to_s, exception: false)

    unless amount&.finite? && amount.positive?
      raise ArgumentError, "Quantity must be a positive number"
    end

    unless amount == amount.round(3)
      raise ArgumentError, "Quantity cannot have more than 3 decimal places"
    end

    amount
  end

  def signed_quantity(movement_type, amount)
    case movement_type.to_s
    when "stock_in"
      amount
    when "stock_out", "wastage"
      -amount
    else
      raise ArgumentError, "Invalid movement type"
    end
  end

  def calculate_new_balance!(quantity_change)
    new_balance = quantity + quantity_change

    if new_balance.negative?
      raise ArgumentError, "Insufficient stock"
    end

    new_balance
  end
end
