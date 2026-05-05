module Command
  module Executable
    extend ActiveSupport::Concern
    include ActiveModel::Model
    include ActiveModel::Attributes

    class_methods do
      def subscriptions
        {}
      end
    end

    def call
      raise NotImplementedError
    end
  end

  module Handler
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      def handles(command_class, method_name)
        @handlers ||= {}
        @handlers[command_class] = method_name
      end

      def handlers
        @handlers || {}
      end
    end

    def event_store
      Rails.configuration.event_store
    end

    def command_bus
      Rails.configuration.command_bus
    end
  end
end
