# frozen_string_literal: true

# Per https://blog.appsignal.com/2020/06/17/\
#   using-service-objects-in-ruby-on-rails.html,
# all service objects should follow the same pattern:

# - Has an initialization method with a params argument.
# - Has a single public method named call.
# - Returns an OpenStruct (we use struct since openstruct has issues)
#   with a success? (we prefix is_) and either a :payload or an :error.
#
#   Save file in ./app/services. Boilerplate:
#
#   class SomeService
#     include ServiceObject
#
#     def initialize; end
#
#     def call
#       ...
#       reply(payload: ...)
#     rescue SomeError
#       reply(error: ...)
#     rescue OtherError
#       reply(error: ...)
#     end
#   end
#
ServiceResult = Struct.new(:error, :payload, keyword_init: true) do
  def is_success?
    !payload.nil? && error.nil?
  end
end

module ServiceObject
  extend ActiveSupport::Concern

  included do
    private_class_method :new

    def self.call(*args, &block)
      new(*args, &block).call
    end

    delegate :logger, to: :Rails

  private

    def reply(options = {})
      options = { payload: nil, error: nil }.merge(options)
      unless options[:payload] || options[:error]
        raise(ArgumentError, ":payload or :error must be given")
      end

      ServiceResult.new(options)
    end
  end
end
