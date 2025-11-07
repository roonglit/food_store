require 'rails_helper'

describe Reservation do
  describe 'associations' do
    it 'belongs to product' do
      reservation = Reservation.reflect_on_association(:product)
      expect(reservation.macro).to eq(:belongs_to)
    end

    it 'belongs to user' do
      reservation = Reservation.reflect_on_association(:user)
      expect(reservation.macro).to eq(:belongs_to)
    end
  end

  describe 'validations' do
    it 'validates presence of reserved_at' do
      reservation = build(:reservation, reserved_at: nil)
      expect(reservation).not_to be_valid
      expect(reservation.errors[:reserved_at]).to include("can't be blank")
    end

    it 'validates presence of expires_at' do
      reservation = build(:reservation, expires_at: nil)
      expect(reservation).not_to be_valid
      expect(reservation.errors[:expires_at]).to include("can't be blank")
    end

    it 'validates uniqueness of product_id' do
      user = create(:user)
      product = create(:product, :red_set)
      create(:reservation, product: product, user: user)

      duplicate_reservation = build(:reservation, product: product, user: user)
      expect(duplicate_reservation).not_to be_valid
      expect(duplicate_reservation.errors[:product_id]).to include('has already been taken')
    end
  end

  describe '#expired?' do
    let(:user) { create(:user) }
    let(:product) { create(:product, :red_set) }

    context 'when reservation has expired' do
      let(:reservation) { create(:reservation, :expired, product: product, user: user) }

      it 'returns true' do
        expect(reservation.expired?).to be true
      end
    end

    context 'when reservation has not expired' do
      let(:reservation) { create(:reservation, product: product, user: user) }

      it 'returns false' do
        expect(reservation.expired?).to be false
      end
    end

    context 'when reservation expires exactly now' do
      it 'returns false (not expired yet)' do
        freeze_time do
          reservation = create(:reservation,
                 product: product,
                 user: user,
                 reserved_at: 1.hour.ago,
                 expires_at: Time.current)

          expect(reservation.expired?).to be false
        end
      end
    end

    context 'when reservation expires 1 second ago' do
      let(:reservation) do
        create(:reservation,
               product: product,
               user: user,
               reserved_at: 2.hours.ago,
               expires_at: 1.second.ago)
      end

      it 'returns true' do
        expect(reservation.expired?).to be true
      end
    end
  end

  describe '.active scope' do
    let(:user) { create(:user) }
    let(:product1) { create(:product, :red_set) }
    let(:product2) { create(:product, :blue_set) }
    let(:product3) { create(:product, :green_set) }

    let!(:active_reservation) { create(:reservation, product: product1, user: user) }
    let!(:expired_reservation) { create(:reservation, :expired, product: product2, user: user) }

    it 'returns only non-expired reservations' do
      expect(Reservation.active).to include(active_reservation)
      expect(Reservation.active).not_to include(expired_reservation)
    end

    it 'returns empty when all reservations are expired' do
      active_reservation.update(expires_at: 1.hour.ago)
      expect(Reservation.active).to be_empty
    end
  end

  describe 'database constraints' do
    let(:user) { create(:user) }
    let(:product) { create(:product, :red_set) }

    it 'enforces unique index on product_id' do
      create(:reservation, product: product, user: user)

      expect {
        # Try to create another reservation for the same product, bypassing validations
        duplicate = Reservation.new(product: product, user: user, reserved_at: Time.current, expires_at: 1.hour.from_now)
        duplicate.save(validate: false)
      }.to raise_error(ActiveRecord::RecordNotUnique)
    end

    it 'requires product via belongs_to validation' do
      reservation = build(:reservation, product: nil, user: user)
      expect(reservation).not_to be_valid
      expect(reservation.errors[:product]).to include("must exist")
    end

    it 'requires user via belongs_to validation' do
      reservation = build(:reservation, product: product, user: nil)
      expect(reservation).not_to be_valid
      expect(reservation.errors[:user]).to include("must exist")
    end
  end

  describe 'cascade deletion' do
    let(:user) { create(:user) }
    let(:product) { create(:product, :red_set) }
    let!(:reservation) { create(:reservation, product: product, user: user) }

    context 'when product is deleted' do
      it 'deletes the reservation' do
        expect { product.destroy }.to change(Reservation, :count).by(-1)
      end
    end

    context 'when user is deleted' do
      it 'deletes the reservation' do
        expect { user.destroy }.to change(Reservation, :count).by(-1)
      end
    end
  end
end
