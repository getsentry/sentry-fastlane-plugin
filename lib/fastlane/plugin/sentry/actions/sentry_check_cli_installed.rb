module Fastlane
  module Actions
    class SentryCheckCliInstalledAction < Action
      def self.run(params)
        Helper::SentryHelper.find_and_check_sentry_cli_path!(params)
        UI.success("Successfully checked that Sentry CLI is installed")
      end

      #####################################################
      # @!group Documentation
      #####################################################

      def self.description
        "Checks that Sentry CLI with the correct version is installed"
      end

      def self.details
        [
          "This action checks that the Sentry CLI given by `sentry_cli_path` meets the minimum version requirements,",
          "or downloads Sentry CLI if `sentry_cli_path` is not set.",
          "You can use it at the start of your lane to ensure that Sentry CLI is correctly installed."
        ].join(" ")
      end

      def self.return_value
        nil
      end

      def self.authors
        ["matt-oakes"]
      end

      def self.is_supported?(platform)
        true
      end

      def self.available_options
        Helper::SentryConfig.common_cli_config_items
      end
    end
  end
end
