RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request

  # Define a helper method to sign in users with proper scope
  config.before(:each, type: :request) do
    def sign_in_user(user)
      sign_in user, scope: :user
    end
  end
end
