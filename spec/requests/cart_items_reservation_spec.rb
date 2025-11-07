require 'rails_helper'

describe "CartItems Reservation Logic" do
  let(:user) { create(:user, :with_cart) }
  let(:other_user) { create(:user, :with_cart) }
  let(:red_product) { create(:product, :red_set) }
  let(:green_product) { create(:product, :green_set) }
  let(:turbo_headers) { { 'Accept' => 'text/vnd.turbo-stream.html' } }

  before do
    sign_in user, scope: :user
  end

  it 'creates a new reservation when adding red product for first time' do
    expect {
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers
    }.to change(Reservation, :count).by(1)

    reservation = red_product.reload.reservation
    expect(reservation).to be_present
    expect(reservation.user).to eq(user)
    expect(reservation.reserved_at).to be_within(1.second).of(Time.current)
    expect(reservation.expires_at).to be_within(1.second).of(1.hour.from_now)
  end

  it 'adds red product to cart' do
    expect {
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers
    }.to change(CartItem, :count).by(1)

    cart_item = user.cart.cart_items.find_by(product: red_product)
    expect(cart_item).to be_present
    expect(cart_item.quantity).to eq(1)
  end

  it 'returns success with turbo_stream when adding red product' do
    post cart_items_path,
         params: { cart_item: { product_id: red_product.id } },
         headers: turbo_headers

    expect(response).to have_http_status(:success)
    expect(response.media_type).to eq('text/vnd.turbo-stream.html')
    expect(response.body).to include('cart_dropdown')
  end

  it 'does not create reservation when adding non-red products' do
    expect {
      post cart_items_path,
           params: { cart_item: { product_id: green_product.id } },
           headers: turbo_headers
    }.not_to change(Reservation, :count)
  end

  it 'adds non-red product to cart normally' do
    expect {
      post cart_items_path,
           params: { cart_item: { product_id: green_product.id } },
           headers: turbo_headers
    }.to change(CartItem, :count).by(1)
  end

  it 'allows adding non-red products even when red product is reserved by another user' do
    create(:reservation, product: red_product, user: other_user)

    expect {
      post cart_items_path,
           params: { cart_item: { product_id: green_product.id } },
           headers: turbo_headers
    }.to change(CartItem, :count).by(1)
  end

  it 'returns 404 or raises RecordNotFound when product does not exist' do
    begin
      post cart_items_path,
           params: { cart_item: { product_id: 99999 } },
           headers: turbo_headers
      expect(response).to have_http_status(:not_found).or have_http_status(:internal_server_error)
    rescue ActiveRecord::RecordNotFound
      expect(true).to be true
    end
  end

  it 'enforces unique constraint for simultaneous reservation attempts' do
    reservation = create(:reservation, product: red_product, user: user)

    expect {
      create(:reservation, product: red_product, user: other_user)
    }.to raise_error(ActiveRecord::RecordInvalid)
  end

  it 'treats reservation as active at exact expiry time' do
    freeze_time do
      reservation = create(:reservation,
                          product: red_product,
                          user: other_user,
                          expires_at: Time.current)

      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(response.body).to include('Red Set is currently reserved')
    end
  end

  it 'treats reservation as expired 1 second after expiry' do
    freeze_time do
      reservation = create(:reservation,
                          product: red_product,
                          user: other_user,
                          expires_at: 1.second.ago)

      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.to change(CartItem, :count).by(1)

      expect(Reservation.exists?(reservation.id)).to be false
    end
  end

  context 'when user already has reservation' do
    before do
      create(:reservation, product: red_product, user: user)
    end

    it 'does not create a new reservation' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.not_to change(Reservation, :count)
    end

    it 'allows user to add product to cart' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.to change(CartItem, :count).by(1)
    end

    it 'allows user to increase quantity' do
      cart_item = create(:cart_item, cart: user.cart, product: red_product, quantity: 1)

      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.not_to change(CartItem, :count)

      expect(cart_item.reload.quantity).to eq(2)
    end
  end

  context 'when another user has active reservation' do
    before do
      create(:reservation, product: red_product, user: other_user)
    end

    it 'does not create cart item' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.not_to change(CartItem, :count)
    end

    it 'does not create a reservation' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.not_to change(Reservation, :count)
    end

    it 'returns error toast via turbo_stream' do
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(response).to have_http_status(:success)
      expect(response.body).to include('toast_container')
      expect(response.body).to include('Red Set is currently reserved')
      expect(response.body).not_to include('cart_dropdown')
    end
  end

  context 'when reservation has expired' do
    let!(:expired_reservation) do
      create(:reservation, :expired, product: red_product, user: other_user)
    end

    it 'deletes the expired reservation' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.not_to change(Reservation, :count)

      expect(Reservation.exists?(expired_reservation.id)).to be false
    end

    it 'creates new reservation for current user' do
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      reservation = red_product.reload.reservation
      expect(reservation).to be_present
      expect(reservation.user).to eq(user)
      expect(reservation.expired?).to be false
    end

    it 'adds product to cart' do
      expect {
        post cart_items_path,
             params: { cart_item: { product_id: red_product.id } },
             headers: turbo_headers
      }.to change(CartItem, :count).by(1)
    end
  end

  context 'multi-user reservation handoff' do
    let(:user_a) { create(:user, :with_cart) }
    let(:user_b) { create(:user, :with_cart) }
    let(:user_c) { create(:user, :with_cart) }

    it 'correctly handles reservation handoff between multiple users' do
      # User A reserves red product
      sign_in user_a, scope: :user
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(red_product.reload.reservation.user).to eq(user_a)

      # User B tries and fails
      sign_out :user
      sign_in user_b, scope: :user
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(response.body).to include('currently reserved')
      expect(user_b.cart.cart_items).to be_empty

      # User A's reservation expires
      red_product.reservation.update(expires_at: 1.second.ago)

      # User B tries again and succeeds
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(red_product.reload.reservation.user).to eq(user_b)
      expect(user_b.cart.cart_items.where(product: red_product)).to exist

      # User C tries and fails (now reserved by User B)
      sign_out :user
      sign_in user_c, scope: :user
      post cart_items_path,
           params: { cart_item: { product_id: red_product.id } },
           headers: turbo_headers

      expect(response.body).to include('currently reserved')
      expect(user_c.cart.cart_items).to be_empty
    end
  end
end
