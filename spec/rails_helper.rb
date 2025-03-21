# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?
# Uncomment the line below in case you have `--require rails_helper` in the `.rspec` file
# that will avoid rails generators crashing because migrations haven't been run yet
# return unless Rails.env.test?
# Add additional requires below this line. Rails is not loaded until this point!

require 'rspec/rails'
require "capybara/rspec"
require 'simplecov'
require "selenium-webdriver"
require "rack_session_access/capybara"
SimpleCov.start

WebMock.disable_net_connect!(
  allow_localhost: true,
  net_http_connect_on_start: true
)

Capybara.server = :puma
Capybara.server_host = 'localhost'
Capybara.server_port = 4444

# Selenium settings per:
#   https://gist.github.com/nruth/864dc9875b4feb183b7b10ddbd25c7f4
chrome_switches = [
  "--no-sandbox",
  "--remote-debugging-port=9222",
  "--disable-default-apps",
  "--disable-extensions",
  "--disable-infobars",
  "--disable-notifications",
  "--disable-password-generation",
  "--disable-password-manager-reauthentication",
  "--disable-password-separated-signin-flow",
  "--disable-popup-blocking",
  "--disable-save-password-bubble",
  "--disable-translate",
  "--disable-dev-shm-usage",
  "--incognito",
  "--mute-audio",
  "--no-default-browser-check",
  "--window-size=1920,1080",
  "--disable-search-engine-choice-screen"
]

chrome_options = Selenium::WebDriver::Chrome::Options.new
chrome_switches.each do |option|
  chrome_options.add_argument(option)
end

chrome_options.add_preference(:download,
  { prompt_for_download: false })
chrome_options.add_preference(
  :credentials_enable_service, false)
chrome_options.add_preference(
  :profile,
  {
    password_manager_enabled: false,
    default_content_settings: { popups: 0 },
    content_settings: {
      pattern_pairs: { "*": {
        "multiple-automatic-downloads": 1 }
      }
    }
  },
)

# according to https://github.com/SeleniumHQ/selenium/blob/master/rb/lib/selenium/webdriver/remote/http/default.rb
# Warning: Setting {#open_timeout} to non-nil values will cause a separate thread to spawn.
# Debuggers that freeze the process will not be able to evaluate any operations if that happens.
DRIVER = Selenium::WebDriver::Remote::Http::Default.
  new(open_timeout: nil, read_timeout: 999999)

Capybara.register_driver(:chrome_headless) do |app|
  chrome_options.add_argument("--headless")

  Capybara::Selenium::Driver.new(
    app,
    browser: :chrome,
    clear_local_storage: true,
    clear_session_storage: true,
    options: chrome_options,
    http_client: DRIVER,
  )
end
Capybara.register_driver(:chrome) do |app|
  Capybara::Selenium::Driver.new(
    app,
    browser: :chrome,
    clear_local_storage: true,
    clear_session_storage: true,
    options: chrome_options,
    http_client: DRIVER,
  )
end

browser = ENV["OBSERVE"].present? ? :chrome : :chrome_headless
Capybara.javascript_driver = browser

if (chrome_bin = ENV.fetch("GOOGLE_CHROME_SHIM", nil))
  Selenium::WebDriver::Chrome.path = chrome_bin
end

# Capybara.app_host =
#   "http://localhost:55555"

# Requires supporting ruby files with custom matchers and macros, etc, in
# spec/support/ and its subdirectories. Files matching `spec/**/*_spec.rb` are
# run as spec files by default. This means that files in spec/support that end
# in _spec.rb will both be required and run as specs, causing the specs to be
# run twice. It is recommended that you do not name files matching this glob to
# end with _spec.rb. You can configure this pattern with the --pattern
# option on the command line or in ~/.rspec, .rspec or `.rspec-local`.
#
# The following line is provided for convenience purposes. It has the downside
# of increasing the boot-up time by auto-requiring all files in the support
# directory. Alternatively, in the individual `*_spec.rb` files, manually
# require only the support files necessary.
#
# Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

# Checks for pending migrations and applies them before tests are run.
# If you are not using ActiveRecord, you can remove these lines.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end
RSpec.configure do |config|
  # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
  config.include FactoryBot::Syntax::Methods

  # If you're not using ActiveRecord, or you'd prefer not to run each of your
  # examples within a transaction, remove the following line or assign false
  # instead of true.
  config.use_transactional_fixtures = true

  config.before(:each, js: true) do
    Capybara.current_driver = browser
  end

  config.after(:each, js: true) do
    Capybara.use_default_driver
  end

  # You can uncomment this line to turn off ActiveRecord support entirely.
  # config.use_active_record = false

  # RSpec Rails uses metadata to mix in different behaviours to your tests,
  # for example enabling you to call `get` and `post` in request specs. e.g.:
  #
  #     RSpec.describe UsersController, type: :request do
  #       # ...
  #     end
  #
  # The different available types are documented in the features, such as in
  # https://rspec.info/features/7-1/rspec-rails
  #
  # You can also this infer these behaviours automatically by location, e.g.
  # /spec/models would pull in the same behaviour as `type: :model` but this
  # behaviour is considered legacy and will be removed in a future version.
  #
  # To enable this behaviour uncomment the line below.
  # config.infer_spec_type_from_file_location!

  # Filter lines from Rails gems in backtraces.
  config.filter_rails_from_backtrace!
  # arbitrary gems may also be filtered via:
  # config.filter_gems_from_backtrace("gem name")

  def login(user)
    visit new_session_path
    fill_in 'email_address', with: user.email_address
    fill_in 'password', with: user.password
    click_button 'Sign in'
  end
end
