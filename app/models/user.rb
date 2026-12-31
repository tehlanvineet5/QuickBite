class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable
  enum :role, {
    customer: "customer",
    admin: "admin"
  }

  has_many :stock_movements, dependent: :restrict_with_error
  has_one :cart, dependent: :destroy

  validates :name, presence: true
end
