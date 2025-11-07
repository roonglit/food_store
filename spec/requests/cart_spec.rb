require 'rails_helper'

RSpec.describe "Carts", type: :request do
  describe "GET /cart" do
    let(:user) { create(:user, :with_cart) }

    before do
      sign_in user, scope: :user
    end

    it "returns http success" do
      get cart_path
      expect(response).to have_http_status(:success)
    end

    context "with cart items" do
      let!(:product) { create(:product, :green_set) }
      let!(:cart_item) { create(:cart_item, cart: user.cart, product: product, quantity: 2) }

      it "displays the cart items" do
        get cart_path
        expect(response).to have_http_status(:success)
        expect(response.body).to include(product.name)
      end
    end
  end
end
