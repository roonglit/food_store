require "rails_helper"

describe Calculator do
  describe ".calculate" do
    let(:user) { create(:user) }
    let(:cart) { create(:cart, user: user) }

    context "with empty cart" do
      before { cart.cart_items.clear }

      it "returns zero total with no rules" do
        result = Calculator.calculate(cart, [])

        expect(result.original_price_cents).to eq(0)
        expect(result.final_price_cents).to eq(0)
        expect(result.total_savings_cents).to eq(0)
        expect(result.applied_rules).to be_empty
      end

      it "returns zero total with rules" do
        rule = create(:buy_x_get_discount_rule)
        result = Calculator.calculate(cart, [rule])

        expect(result.original_price_cents).to eq(0)
        expect(result.final_price_cents).to eq(0)
        expect(result.total_savings_cents).to eq(0)
        expect(result.applied_rules).to be_empty
      end
    end

    context "with cart items but no applicable rules" do
      # Setup product that won't match any rule's criteria (red set vs orange/pink/green rule)
      let!(:product) { create(:product, :red_set, price: Money.new(1000, "THB")) }
      let!(:cart_item) { create(:cart_item, cart: cart, product: product, quantity: 1) }

      it "returns original price when no rules provided" do
        result = Calculator.calculate(cart, [])

        expect(result.original_price_cents).to eq(1000)
        expect(result.final_price_cents).to eq(1000)
        expect(result.total_savings_cents).to eq(0)
        expect(result.applied_rules).to be_empty
      end

      it "returns original price when rules don't apply" do
        # Rule targets orange/pink/green sets, but cart has red set
        rule = create(:buy_x_get_discount_rule)
        result = Calculator.calculate(cart, [rule])

        expect(result.original_price_cents).to eq(1000)
        expect(result.final_price_cents).to eq(1000)
        expect(result.total_savings_cents).to eq(0)
        expect(result.applied_rules).to be_empty
      end
    end

    context "with BuyXGetDiscountRule" do
      # Create the rule that this context is testing
      let(:rule) { create(:buy_x_get_discount_rule) } # Buy 2 Get 5% for orange/pink/green

      context "when quantity meets requirement" do
        let!(:orange_product) { create(:product, :orange_set, price: Money.new(10000, "THB")) }
        let!(:cart_item1) { create(:cart_item, cart: cart, product: orange_product, quantity: 2) }

        it "applies discount correctly" do
          result = Calculator.calculate(cart, [rule])

          original_total = 20000 # 2 * 10000
          expected_discount = (10000 * 2 * 0.05).to_i # 5% of 2 items = 1000
          expected_final = original_total - expected_discount

          expect(result.original_price_cents).to eq(original_total)
          expect(result.final_price_cents).to eq(expected_final)
          expect(result.total_savings_cents).to eq(expected_discount)
          expect(result.applied_rules.length).to eq(1)
          expect(result.applied_rules.first[:name]).to eq(rule.name)
          expect(result.applied_rules.first[:type]).to eq("Buy X Get Discount Rule")
        end

        it "includes discounted items in metadata" do
          result = Calculator.calculate(cart, [rule])

          expect(result.discounted_items.length).to eq(1)
          expect(result.discounted_items.first[:name]).to eq(orange_product.name)
          expect(result.discounted_items.first[:discounted_amount_cents]).to eq(1000)
        end
      end

      context "when quantity exceeds requirement (multiple sets)" do
        let!(:orange_product) { create(:product, :orange_set, price: Money.new(10000, "THB")) }
        let!(:cart_item1) { create(:cart_item, cart: cart, product: orange_product, quantity: 5) }

        it "applies discount for multiple sets" do
          result = Calculator.calculate(cart, [rule])

          original_total = 50000 # 5 * 10000
          # 5 items = 2 sets of discount (items 1-2, items 3-4, item 5 no discount)
          sets_count = 5 / 2 # = 2 sets
          expected_discount = (10000 * 2 * 0.05 * sets_count).to_i # 2000
          expected_final = original_total - expected_discount

          expect(result.original_price_cents).to eq(original_total)
          expect(result.final_price_cents).to eq(expected_final)
          expect(result.total_savings_cents).to eq(expected_discount)
        end
      end

      context "with mixed products (some applicable, some not)" do
        let!(:orange_product) { create(:product, :orange_set, price: Money.new(10000, "THB")) }
        let!(:red_product) { create(:product, :red_set, price: Money.new(5000, "THB")) }
        let!(:cart_item1) { create(:cart_item, cart: cart, product: orange_product, quantity: 2) }
        let!(:cart_item2) { create(:cart_item, cart: cart, product: red_product, quantity: 3) }

        it "only applies discount to applicable products" do
          result = Calculator.calculate(cart, [rule])

          original_total = (2 * 10000) + (3 * 5000) # 35000
          # Only orange products get discount
          expected_discount = (10000 * 2 * 0.05).to_i # 1000
          expected_final = original_total - expected_discount

          expect(result.original_price_cents).to eq(original_total)
          expect(result.final_price_cents).to eq(expected_final)
          expect(result.total_savings_cents).to eq(expected_discount)
          expect(result.discounted_items.length).to eq(1)
          expect(result.discounted_items.first[:name]).to eq(orange_product.name)
        end
      end

      context "when quantity is below requirement" do
        let!(:orange_product) { create(:product, :orange_set, price: Money.new(10000, "THB")) }
        let!(:cart_item1) { create(:cart_item, cart: cart, product: orange_product, quantity: 1) }

        it "does not apply discount" do
          result = Calculator.calculate(cart, [rule])

          expect(result.original_price_cents).to eq(10000)
          expect(result.final_price_cents).to eq(10000)
          expect(result.total_savings_cents).to eq(0)
          expect(result.applied_rules).to be_empty
          expect(result.discounted_items).to be_empty
        end
      end
    end

    context "with cart containing items" do
      let!(:product) { create(:product, price: Money.new(10000, "THB")) }
      let!(:cart_item) { create(:cart_item, cart: cart, product: product, quantity: 1) }

      context "with MemberGetDiscountRule" do
        # Create the rule that this context is testing
        let(:rule) { create(:member_get_discount_rule) }

        context "when cart has member card" do
          before { cart.update(card_number: "1234567890") }

          it "applies member discount" do
            result = Calculator.calculate(cart, [rule])

            original_total = 10000
            expected_discount = (original_total * 0.10).to_i # 10% = 1000
            expected_final = original_total - expected_discount

            expect(result.original_price_cents).to eq(original_total)
            expect(result.final_price_cents).to eq(expected_final)
            expect(result.total_savings_cents).to eq(expected_discount)
            expect(result.member_discount_cents).to eq(expected_discount)
            expect(result.applied_rules.length).to eq(1)
            expect(result.applied_rules.first[:type]).to eq("Percentage Discount")
          end
        end

        context "when cart has no member card" do
          before { cart.update(card_number: nil) }

          it "does not apply member discount" do
            result = Calculator.calculate(cart, [rule])

            expect(result.original_price_cents).to eq(10000)
            expect(result.final_price_cents).to eq(10000)
            expect(result.total_savings_cents).to eq(0)
            expect(result.member_discount_cents).to eq(0)
            expect(result.applied_rules).to be_empty
          end
        end
      end
    end

    context "with multiple rules (stacking)" do
      let!(:orange_product) { create(:product, :orange_set, price: Money.new(10000, "THB")) }
      let!(:cart_item) { create(:cart_item, cart: cart, product: orange_product, quantity: 2) }

      before { cart.update(card_number: "1234567890") }

      it "applies rules in priority order" do
        buy_rule = create(:buy_x_get_discount_rule, priority: 0) # 5% discount
        member_rule = create(:member_get_discount_rule, priority: 1) # 10% discount

        result = Calculator.calculate(cart, [buy_rule, member_rule])

        original_total = 20000 # 2 * 10000
        
        # First rule: Buy X Get Discount (5% on 2 items)
        first_discount = (10000 * 2 * 0.05).to_i # 1000
        after_first_rule = original_total - first_discount # 19000
        
        # Second rule: Member discount (10% on remaining total)
        second_discount = (after_first_rule * 0.10).to_i # 1900
        final_total = after_first_rule - second_discount # 17100

        expect(result.original_price_cents).to eq(original_total)
        expect(result.final_price_cents).to eq(final_total)
        expect(result.total_savings_cents).to eq(first_discount + second_discount)
        expect(result.applied_rules.length).to eq(2)
        expect(result.member_discount_cents).to eq(second_discount)
      end
    end

    context "with PriceContext input" do
      let!(:product) { create(:product, price: Money.new(5000, "THB")) }
      let!(:cart_item) { create(:cart_item, cart: cart, product: product, quantity: 2) }

      it "accepts PriceContext object directly" do
        price_context = PriceContext.new(cart)
        rule = create(:member_get_discount_rule)
        cart.update(card_number: "1234567890")

        result = Calculator.calculate(price_context, [rule])

        expect(result.original_price_cents).to eq(10000)
        expect(result.final_price_cents).to eq(9000) # 10% discount
        expect(result.total_savings_cents).to eq(1000)
      end
    end

    it "handles nil rules gracefully" do
      result = Calculator.calculate(cart, nil)

      expect(result.original_price_cents).to eq(0)
      expect(result.final_price_cents).to eq(0)
    end

    it "handles empty rules array" do
      result = Calculator.calculate(cart, [])

      expect(result.original_price_cents).to eq(0)
      expect(result.final_price_cents).to eq(0)
      expect(result.applied_rules).to be_empty
    end
  end
end