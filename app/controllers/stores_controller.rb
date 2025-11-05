class StoresController < ApplicationController
  def show
    @products = Product.all
  end
end
