require 'rails_helper'

RSpec.describe "CartItems", type: :request do
  describe "GET /create" do
    it "returns http success" do
      get "/cart_item/create"
      expect(response).to have_http_status(:success)
    end
  end

end
