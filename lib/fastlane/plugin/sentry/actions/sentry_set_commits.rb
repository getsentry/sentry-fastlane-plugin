module Fastlane
  module Actions
    class SentrySetCommitsAction < Action
      def self.run(params)
        require 'shellwords'

        Helper::SentryConfig.parse_api_params(params)

        version = params[:version]
        version = "#{params[:app_identifier]}@#{params[:version]}" if params[:app_identifier]
        version = "#{version}+#{params[:build]}" if params[:build]

        command = [
          "release",
          "set-commits",
          Helper::SentryHelper.release_arg(params, version)
        ]

        command.push('--auto') if params[:auto]
        command.push('--clear') if params[:clear]
        # Without a mode, v3 read local git history and v4 asks the repository integration first, so keep v3's default
        command.push('--local') if params[:local] || !(params[:auto] || params[:clear] || params[:commit])
        Helper::SentryHelper.warn_ignored_params(params, [:ignore_missing])
        command.push('--initial-depth').push(params[:initial_depth]) unless params[:initial_depth].nil?
        command.push('--commit').push(params[:commit]) unless params[:commit].nil?

        Helper::SentryHelper.call_sentry_cli(params, command)
        UI.success("Successfully set commits for release: #{version}")
      end

      #####################################################
      # @!group Documentation
      #####################################################

      def self.description
        "Set commits of a release"
      end

      def self.details
        [
          "This action allows you to set commits in a release for a project on Sentry.",
          "See https://docs.sentry.io/cli/releases/#sentry-cli-commit-integration for more information."
        ].join(" ")
      end

      def self.available_options
        Helper::SentryConfig.common_api_config_items + [
          FastlaneCore::ConfigItem.new(key: :version,
                                       description: "Release version on Sentry"),
          FastlaneCore::ConfigItem.new(key: :app_identifier,
                                       short_option: "-a",
                                       env_name: "SENTRY_APP_IDENTIFIER",
                                       description: "App Bundle Identifier, prepended to version",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :build,
                                       short_option: "-b",
                                       description: "Release build on Sentry",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :auto,
                                       description: "Enable completely automated commit management",
                                       is_string: false,
                                       default_value: false),
          FastlaneCore::ConfigItem.new(key: :clear,
                                       description: "Clear all current commits from the release",
                                       is_string: false,
                                       default_value: false),
          FastlaneCore::ConfigItem.new(key: :commit,
                                       description: "Commit spec, see `sentry release set-commits --help` for more information",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :ignore_missing,
                                       description: "When enabled, if the previous release commit was not found in the repository, will create a release with the default commits count (or the one specified with `--initial-depth`) instead of failing the command. Ignored, because Sentry CLI v4 has no equivalent",
                                       is_string: false,
                                       default_value: false),
          FastlaneCore::ConfigItem.new(key: :local,
                                       description: "Set commits of a release from local git. This requires that the command \
                                       is run from within a git repository. Sentry CLI will then automatically find \
                                       remotely configured repositories and discover commits",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :initial_depth,
                                       description: "Set the number of commits of the initial release. The default is 20",
                                       type: Integer,
                                       optional: true)
        ]
      end

      def self.return_value
        nil
      end

      def self.authors
        ["brownoxford"]
      end

      def self.is_supported?(platform)
        true
      end
    end
  end
end
