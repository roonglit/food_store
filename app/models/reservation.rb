class Reservation < ApplicationRecord
  belongs_to :product
  belongs_to :user

  validates :product_id, uniqueness: true
  validates :reserved_at, :expires_at, presence: true

  def expired?
    Time.current > expires_at
  end

  def self.active
    where("expires_at > ?", Time.current)
  end
end
