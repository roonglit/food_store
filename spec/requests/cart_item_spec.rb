require 'rails_helper'

RSpec.describe "CartItems", type: :request do
  describe "POST /cart_items" do
    let(:user) { create(:user, :with_cart) }
    let(:product) { create(:product, :green_set) }

    before do
      sign_in user, scope: :user
    end

    context "when adding a non-red product" do
      it "creates a cart item successfully" do
        expect {
          post cart_items_path,
               params: { cart_item: { product_id: product.id } },
               headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.to change(CartItem, :count).by(1)

        expect(response).to have_http_status(:success)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end
    end

    context "when adding a red product" do
      let(:red_product) { create(:product, :red_set) }

      it "creates a reservation and cart item" do
        expect {
          post cart_items_path,
               params: { cart_item: { product_id: red_product.id } },
               headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
        }.to change(CartItem, :count).by(1)
         .and change(Reservation, :count).by(1)

        expect(response).to have_http_status(:success)
        expect(red_product.reload.reservation).to be_present
        expect(red_product.reservation.user).to eq(user)
      end

      context "when another user tries to add the red product" do
        let(:other_user) { create(:user, :with_cart) }

        before do
          # First user reserves the red product
          post cart_items_path,
               params: { cart_item: { product_id: red_product.id } },
               headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
          sign_out :user
          sign_in other_user, scope: :user
        end

        it "shows an error message and doesn't create cart item" do
          expect {
            post cart_items_path,
                 params: { cart_item: { product_id: red_product.id } },
                 headers: { 'Accept' => 'text/vnd.turbo-stream.html' }
          }.not_to change(CartItem, :count)

          expect(response).to have_http_status(:success)
          expect(response.body).to include("Red Set is currently reserved")
        end
      end
    end
  end
end
