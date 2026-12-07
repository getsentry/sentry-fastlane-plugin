module Fastlane
  module Actions
    class SentryUploadSourcemapAction < Action
      def self.run(params)
        require 'shellwords'

        Helper::SentryConfig.parse_api_params(params)

        version = params[:version]
        version = "#{params[:app_identifier]}@#{params[:version]}" if params[:app_identifier]
        version = "#{version}+#{params[:build]}" if params[:build]

        args = ["--release", version]
        args.push('--no-rewrite') unless params[:rewrite]
        args.push('--strip-prefix').push(params[:strip_prefix]) if params[:strip_prefix]
        args.push('--strip-common-prefix') if params[:strip_common_prefix]
        args.push('--url-prefix').push(params[:url_prefix]) unless params[:url_prefix].nil?
        args.push('--dist').push(params[:dist]) unless params[:dist].nil?
        args += Helper::SentryHelper.wait_args(params)

        unless params[:ignore].nil?
          # normalize to array
          unless params[:ignore].kind_of?(Enumerable)
            params[:ignore] = [params[:ignore]]
          end
          # no nil or empty strings
          params[:ignore].reject! do |e|
            e.strip.empty?
          rescue StandardError
            true
          end
          params[:ignore].each do |pattern|
            args.push('--ignore').push(pattern)
          end
        end

        args.push('--ignore-file').push(params[:ignore_file]) unless params[:ignore_file].nil?

        # Sentry CLI v4 only considers .js, .cjs and .mjs by default, so keep v3's React Native bundle extensions
        Array(params[:ext] || DEFAULT_EXTENSIONS).each do |extension|
          args.push('--ext').push(extension)
        end

        Helper::SentryHelper.warn_ignored_params(params, [:url_suffix, :note, :validate, :decompress, :no_sourcemap_reference, :bundle, :bundle_sourcemap, :strict])
        Helper::SentryHelper.warn_ignored_params(params, [:debug_id_reference], 'is what Sentry CLI v4 always does')

        upload_targets(params[:sourcemap]).each do |target|
          Helper::SentryHelper.call_sentry_cli(params, ["sourcemap", "upload", target] + args)
        end
        UI.success("Successfully uploaded files to release: #{version}")
      end

      DEFAULT_EXTENSIONS = ['js', 'cjs', 'mjs', 'jsbundle', 'bundle']

      # Sentry CLI v4 uploads one directory or glob per call, and only uploads JS files with their sourcemap.
      # Files in the same directory become one glob that names both files of each pair, such as
      # `dir/{main.jsbundle,main.jsbundle.map}`, because a brace with a single name is not a glob.
      def self.upload_targets(paths)
        directories, files = paths.partition { |path| File.directory?(path) }
        globs = files.group_by { |path| File.dirname(path) }.map do |dir, dir_files|
          names = dir_files.flat_map do |file|
            js = File.basename(file).delete_suffix('.map')
            [js, "#{js}.map"]
          end
          File.join(dir, "{#{names.uniq.join(',')}}")
        end
        directories + globs
      end

      #####################################################
      # @!group Documentation
      #####################################################

      def self.description
        "Upload one or more sourcemap(s) to a release of a project on Sentry"
      end

      def self.details
        [
          "This action allows you to upload one or more sourcemap(s) to a release of a project on Sentry.",
          "See https://docs.sentry.io/learn/cli/releases/#upload-sourcemaps for more information."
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
          FastlaneCore::ConfigItem.new(key: :dist,
                                       description: "Distribution in release",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :sourcemap,
                                       description: "Path or an array of paths to upload: directories, or JS files and their sourcemaps. Sentry CLI v4 uploads a JS file only with its sourcemap, which must be in the same directory",
                                       type: Array,
                                       verify_block: proc do |values|
                                         [*values].each do |value|
                                           UI.user_error! "Could not find sourcemap at path '#{value}'" unless File.exist?(value)
                                         end
                                       end),
          FastlaneCore::ConfigItem.new(key: :rewrite,
                                       description: "Inject debug IDs into the JS files and sourcemaps before upload. Sentry CLI v4 changes the files on disk",
                                       default_value: false,
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :strip_prefix,
                                       conflicting_options: [:strip_common_prefix],
                                       description: "Chop-off a prefix from uploaded files. Strips the given prefix from all \
                                       sources references inside the upload sourcemaps (paths used within the sourcemap \
                                       content, to map minified code to it's original source). Only sources that start \
                                       with the given prefix will be stripped. This will not modify the uploaded sources \
                                       paths",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :strip_common_prefix,
                                       conflicting_options: [:strip_prefix],
                                       description: "Automatically guess what the common prefix is and chop that one off",
                                       default_value: false,
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :url_prefix,
                                       description: "Sets a URL prefix in front of all files",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :url_suffix,
                                       description: "Sets a URL suffix to append to all filenames. Ignored, because Sentry CLI v4 has no equivalent",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :note,
                                       description: "Adds an optional note to the uploaded artifact bundle. Ignored, because Sentry CLI v4 has no equivalent",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :validate,
                                       description: "Enable basic sourcemap validation. Ignored, because Sentry CLI v4 has no equivalent",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :decompress,
                                       description: "Enable files gzip decompression prior to upload. Ignored, because Sentry CLI v4 has no equivalent",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :wait,
                                       description: "Wait for the server to fully process uploaded files",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :wait_for,
                                       description: "Wait for the server to fully process uploaded files, but at most \
                                       for the given number of seconds",
                                       type: Integer,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :no_sourcemap_reference,
                                       description: "Disable emitting of automatic sourcemap references. By default the \
                                       tool will store a 'Sourcemap' header with minified files so that sourcemaps \
                                       are located automatically if the tool can detect a link. If this causes issues \
                                       it can be disabled. Ignored, because Sentry CLI v4 has no equivalent",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :debug_id_reference,
                                       description: "Enable emitting of automatic debug id references. By default Debug ID \
                                       reference has to be present both in the source and the related sourcemap. But in \
                                       cases of binary bundles, the tool can't verify presence of the Debug ID. This flag \
                                       allows use of Debug ID from the linked sourcemap. Ignored, because Sentry CLI v4 always does this",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :bundle,
                                       description: "Path to the application bundle (indexed, file, or regular). Ignored, because Sentry CLI v4 has no equivalent",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :bundle_sourcemap,
                                       description: "Path to the bundle sourcemap. Ignored, because Sentry CLI v4 has no equivalent",
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :ext,
                                       description: "Set the file extensions that are considered for upload. This overrides \
                                       the default extensions. To add an extension, all default extensions must be repeated. \
                                       Specify once per extension. Defaults to: js, cjs, mjs, jsbundle, bundle",
                                       type: Array,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :strict,
                                       description: "Fail with a non-zero exit code if the specified source map file cannot be uploaded. Ignored, because Sentry CLI v4 has no equivalent",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :ignore,
                                       description: "Ignores all files and folders matching the given glob or array of globs",
                                       is_string: false,
                                       optional: true),
          FastlaneCore::ConfigItem.new(key: :ignore_file,
                                       description: "Ignore all files and folders specified in the given ignore file, e.g. .gitignore",
                                       optional: true)
        ]
      end

      def self.return_value
        nil
      end

      def self.authors
        ["wschurman"]
      end

      def self.is_supported?(platform)
        true
      end
    end
  end
end
