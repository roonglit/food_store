# Food Store

A Rails 8 application for an online food store with shopping cart functionality and discount calculation system.

## Quick Start with Docker

### Prerequisites
- Docker installed on your system

### Build and Run

1. Build the Docker image:
```bash
docker build -t food_store .
```

2. Run the container:
```bash
docker run -it -p 80:80 food_store
```

3. Access the application at `http://localhost`

### Using the Application

1. **Register an Account**
   - Navigate to the homepage
   - Click on "Sign Up" or register link
   - Fill in your details and create an account

2. **Add Items to Cart**
   - Browse the available products
   - Click "Add to Cart" for items you want to purchase
   - Specify the quantity as needed

3. **View Your Cart**
   - Click the cart icon at the top of the page
   - Select "View Cart" to see all items in your cart

4. **Manage Cart Items**
   - Increase or decrease the quantity of items
   - Remove items by setting quantity to 0 or using the remove button

5. **Calculate Total with Discounts**
   - Click the "Calculate" button
   - The system will display:
     - Original price
     - Applied discounts (if any)
     - Final price after discounts

## Local Development Setup

### Prerequisites

- **Ruby**: 3.4.6
- **Rails**: 8.1.1
- **SQLite3**: For database
- **Node.js**: For JavaScript dependencies
- **Yarn**: For package management

### Installing Ruby

#### Using mise (Recommended)

[mise](https://mise.jdx.dev/) is a polyglot tool version manager that replaces tools like rbenv, nvm, pyenv, etc.

1. Install mise:
```bash
# macOS
brew install mise

# Linux (Ubuntu/Debian)
curl https://mise.run | sh

# Linux (Arch)
sudo pacman -S mise

# Other platforms - use the universal installer
curl https://mise.run | sh
```

2. Activate mise in your shell:
```bash
# For bash
echo 'eval "$(mise activate bash)"' >> ~/.bashrc
source ~/.bashrc

# For zsh
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
source ~/.zshrc
```

3. Install Ruby 3.4.6:
```bash
mise use -g ruby@3.4.6
```

This command will install Ruby 3.4.6 and set it as your global default.

4. Verify installation:
```bash
ruby -v  # Should show ruby 3.4.6
```

#### Using RVM (Alternative)

```bash
\curl -sSL https://get.rvm.io | bash -s stable
source ~/.rvm/scripts/rvm
rvm install 3.4.6
rvm use 3.4.6 --default
```

### Installing Rails and Dependencies

1. Install Bundler:
```bash
gem install bundler
```

2. Install Rails and project dependencies:
```bash
bundle install
```

3. Install JavaScript dependencies:
```bash
yarn install
```

### Database Setup

```bash
# Create the database
rails db:create

# Run migrations
rails db:migrate

# Seed the database (if seeds exist)
rails db:seed
```

### Running the Application Locally

```bash
# Start the Rails server
rails server

# Or use the dev server (if using Procfile.dev)
bin/dev
```

Access the application at `http://localhost:3000`

## Running Tests

This project uses RSpec for testing.

### Run All Tests

```bash
bundle exec rspec
```

### Run Specific Test Files

```bash
# Run model specs
bundle exec rspec spec/models

# Run request specs
bundle exec rspec spec/requests

# Run a specific spec file
bundle exec rspec spec/lib/calculator_spec.rb
```

### Run Tests with Documentation Format

```bash
bundle exec rspec --format documentation
```

### Test File Locations

The test suite is organized as follows:

```
spec/
├── lib/
│   └── calculator_spec.rb          # Tests for discount calculator
├── models/
│   └── reservation_spec.rb         # Tests for reservation model
├── requests/
│   ├── cart_spec.rb                # Tests for cart endpoints
│   ├── cart_item_spec.rb           # Tests for cart item management
│   └── cart_items_reservation_spec.rb  # Tests for cart reservations
├── factories/                       # Factory definitions for test data
├── support/                         # Test support files
└── rails_helper.rb                 # RSpec Rails configuration
```

## Key Features

- User authentication (Devise)
- Shopping cart management
- Product catalog
- Dynamic discount calculation system
  - Buy X Get Discount rules
  - Member discount rules
  - Multiple rule stacking
- Responsive UI (Tailwind CSS)

### Pricing Rules Engine

The application features a flexible pricing rules engine built with Single Table Inheritance (STI) that allows for complex discount calculations and rule stacking.

**To learn more about how the calculator works**, check out this article:
[Building an E-Commerce Pricing Rules Engine with Single Table Inheritance in Ruby on Rails](https://medium.com/@roonglit/building-an-e-commerce-pricing-rules-engine-with-single-table-inheritance-in-ruby-on-rails-859d6721a013)

## Technology Stack

- **Ruby**: 3.4.6
- **Rails**: 8.1.1
- **Database**: SQLite3
- **Authentication**: Devise
- **Styling**: Tailwind CSS
- **Testing**: RSpec with FactoryBot
- **Money Handling**: Money-Rails
- **Asset Pipeline**: Propshaft
- **JavaScript**: Import Maps with Stimulus & Turbo

## Project Structure

```
app/
├── controllers/     # Application controllers
├── models/          # Active Record models
├── views/           # View templates
├── helpers/         # View helpers
└── lib/             # Custom libraries (e.g., Calculator)

config/              # Application configuration
db/                  # Database files and migrations
spec/                # Test suite
public/              # Static files
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Ensure all tests pass (`bundle exec rspec`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## License

This project is available for use under the terms specified in the license file.
