describe Fastlane do
  describe Fastlane::FastFile do
    describe "debug-files upload" do
      it "includes --path if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path'
            )
        end").runner.execute(:test)
      end

      it "supports mupltiple paths as array" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "fixture-path-2", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: ['fixture-path', 'fixture-path-2']
            )
        end").runner.execute(:test)
      end

      it "supports mupltiple paths as comma seperated values" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "fixture-path-2", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path,fixture-path-2'
            )
        end").runner.execute(:test)
      end

      it "includes --path fallback if not present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", ".", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              auth_token: 'fixture-auth-token'
            )
        end").runner.execute(:test)
      end

      it "uses DSYM_OUTPUT_PATH from lane context when path is not provided" do
        require 'fastlane'
        mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'

        # Set the shared value on the correct module BEFORE parsing the lane
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = mock_dsym_path

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", mock_dsym_path, "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              auth_token: 'fixture-auth-token'
            )
        end").runner.execute(:test)
      end

      it "falls back to '.' when DSYM_OUTPUT_PATH is empty string" do
        require 'fastlane'

        # Set the shared value to empty string
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = ''

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", ".", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              auth_token: 'fixture-auth-token'
            )
        end").runner.execute(:test)
      end

      it "falls back to '.' when DSYM_OUTPUT_PATH is nil" do
        require 'fastlane'

        # Set the shared value to nil explicitly
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = nil

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", ".", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              auth_token: 'fixture-auth-token'
            )
        end").runner.execute(:test)
      end

      it "uses explicitly provided path over DSYM_OUTPUT_PATH" do
        require 'fastlane'
        mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'
        explicit_path = './explicit/path'

        # Set the shared value, but explicit path should override it
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = mock_dsym_path

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", explicit_path, "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              auth_token: 'fixture-auth-token',
              path: '#{explicit_path}'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value dsym" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "dsym", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'dsym'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value elf" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "elf", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'elf'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value breakpad" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "breakpad", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'breakpad'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value pdb" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "pdb", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'pdb'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value pe" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "pe", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'pe'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value sourcebundle" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "sourcebundle", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'sourcebundle'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value dxil" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "dxil", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'dxil'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value jvm" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "jvm", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'jvm'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value portablepdb" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "portablepdb", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'portablepdb'
            )
        end").runner.execute(:test)
      end

      it "includes --type for value wasm" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--type", "wasm", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              type: 'wasm'
            )
        end").runner.execute(:test)
      end

      it "fails with unknown --type value" do
        dsym_path_1 = File.absolute_path './assets/this_does_not_exist.app.dSYM.zip'

        expect do
          described_class.new.parse("lane :test do
              sentry_debug_files_upload(
                path: 'fixture-path',
                type: 'unknown'
              )
          end").runner.execute(:test)
        end.to raise_error("Invalid value 'unknown'")
      end

      it "includes --no_unwind when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-unwind", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              no_unwind: true
            )
        end").runner.execute(:test)
      end

      it "includes --no_debug when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-debug", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              no_debug: true
            )
        end").runner.execute(:test)
      end

      it "includes --no_sources when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-sources", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              no_sources: true
            )
        end").runner.execute(:test)
      end

      it "includes --id if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--id", "fixture-id", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              id: 'fixture-id'
            )
        end").runner.execute(:test)
      end

      it "includes --require_all when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--require-all", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              require_all: true
            )
        end").runner.execute(:test)
      end

      it "warns that symbol_maps is ignored" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::UI).to receive(:important).with("`symbol_maps` has no equivalent in Sentry CLI v4, so it is ignored.")
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              symbol_maps: 'fixture-symbol_maps'
            )
        end").runner.execute(:test)
      end

      it "includes --derived_data when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--derived-data", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              derived_data: true
            )
        end").runner.execute(:test)
      end

      it "includes --no_zips when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-zips", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              no_zips: true
            )
        end").runner.execute(:test)
      end

      it "includes --no_upload when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-upload", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              no_upload: true
            )
        end").runner.execute(:test)
      end

      it "includes --include_sources when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--include-sources", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              include_sources: true
            )
        end").runner.execute(:test)
      end

      it "dont include --include_sources when false" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              include_sources: false
            )
        end").runner.execute(:test)
      end

      it "includes --wait when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              wait: true
            )
        end").runner.execute(:test)
      end

      it "passes --no-wait for a zero wait_for" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              wait_for: 0
            )
        end").runner.execute(:test)
      end

      it "includes --wait=<seconds> for wait_for" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--wait=60"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              wait_for: 60
            )
        end").runner.execute(:test)
      end

      it "includes --il2cpp_mapping when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["debug-files", "upload", "fixture-path", "--il2cpp-mapping", "--no-wait"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_debug_files_upload(
              path: 'fixture-path',
              il2cpp_mapping: true
            )
        end").runner.execute(:test)
      end
    end
  end
end
