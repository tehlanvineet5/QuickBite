class Location < ApplicationRecord
  self.skip_time_zone_conversion_for_attributes = [ :opening_time, :closing_time ]

  normalizes :name, with: ->(name) { name.strip }

  has_many :inventories, dependent: :restrict_with_error
  has_many :carts, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :slug, presence: true, uniqueness: true
  validates :address, :opening_time, :closing_time, presence: true

  validates :pickup_capacity, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 1,
    less_than_or_equal_to: 100
  }

  validate :closing_time_after_opening_time

  before_validation :generate_slug, on: :create
  before_create :assign_default_location
  before_destroy :prevent_default_location_deletion

  def make_default!
    self.class.transaction do
      lock_locations
      reload

      self.class.where(default_location: true)
                .where.not(id: id)
                .update_all(
                  default_location: false,
                  updated_at: Time.current
                )
      update!(default_location: true)
    end
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "name", "address" ]
  end

  def self.ransackable_associations(auth_object = nil)
    []
  end

  private

  def closing_time_after_opening_time
    return if opening_time.blank? || closing_time.blank?

    if closing_time <= opening_time
      errors.add(:closing_time, "must be after opening time")
    end
  end

  def generate_slug
    self.slug = name.to_s.parameterize
  end

  def assign_default_location
    lock_locations
    self.default_location = !self.class.exists?
  end

  def lock_locations
    self.class.with_connection do |connection|
      connection.execute(
        "LOCK TABLE locations IN SHARE ROW EXCLUSIVE MODE"
      )
    end
  end

  def prevent_default_location_deletion
    lock_locations

    return unless self.class.exists?(id: id, default_location: true)

    errors.add(:base, "Default location cannot be deleted")
    throw :abort
  end
end
