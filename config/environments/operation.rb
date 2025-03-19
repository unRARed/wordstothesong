# frozen_string_literal: true

require Rails.root.join("config/environments/production")

# This environment is for processing heavy
# background work on a local Mac.
Rails.application.configure do
  config.hosts = [ "unrared.myqnapcloud.com:3691" ]
end
