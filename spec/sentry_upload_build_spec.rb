module Fastlane
  module Actions
    def self.lane_context
      @lane_context ||= {}
    end
  end

  module SharedValues
    XCODEBUILD_ARCHIVE = :xcodebuild_archive unless defined?(XCODEBUILD_ARCHIVE)
  end
end

describe Fastlane do
  describe Fastlane::FastFile do
    describe "upload build" do
      # We'll use the dSYM file as a mock xcarchive for testing since we need an existing file
      let(:mock_xcarchive_path) { File.absolute_path './assets/SwiftExample.app.dSYM.zip' }

      before do
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = nil
      end

      it "fails when xcarchive path does not exist" do
        non_existent_path = './assets/NonExistent.xcarchive'

        expect do
          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{non_existent_path}')
          end").runner.execute(:test)
        end.to raise_error("Could not find xcarchive at path '#{non_existent_path}'")
      end

      it "fails when file is not an xcarchive" do
        # Mock a file that exists but doesn't have .xcarchive extension
        invalid_archive_path = './assets/test.zip'

        allow(File).to receive(:exist?).and_call_original
        expect(File).to receive(:exist?).with(invalid_archive_path).and_return(true)

        expect do
          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{invalid_archive_path}')
          end").runner.execute(:test)
        end.to raise_error("Path '#{invalid_archive_path}' is not an xcarchive")
      end

      it "calls sentry-cli with basic parameters" do
        # Mock the file to have .xcarchive extension
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}')
        end").runner.execute(:test)
      end

      it "sets SENTRY_BUILD_URL from sentry-cli output" do
        mock_path = './assets/Test.xcarchive'
        build_url = 'https://test-org.sentry.io/preprod/size/42'
        # call_sentry_cli joins output lines without a separator
        cli_output = "Successfully uploaded 1 file to Sentry- #{mock_path} (#{build_url})"

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).and_return(cli_output)
        allow(Fastlane::UI).to receive(:success)
        expect(Fastlane::UI).to receive(:success).with("Build URL: #{build_url}")

        result = described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}')
        end").runner.execute(:test)

        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::SENTRY_BUILD_URL]).to eq(build_url)
        expect(result).to be_nil
      end

      it "clears SENTRY_BUILD_URL when sentry-cli output has no build URL" do
        mock_path = './assets/Test.xcarchive'
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::SENTRY_BUILD_URL] = 'https://test-org.sentry.io/preprod/size/1'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).and_return("Successfully uploaded 3 files to Sentry")

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}')
        end").runner.execute(:test)

        expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::SENTRY_BUILD_URL]).to be_nil
      end

      describe "extract_build_url" do
        # call_sentry_cli strips each output line and joins them without a separator
        def cli_output(build_line)
          "Successfully uploaded 1 file to Sentry#{build_line}"
        end

        def extract(output)
          Fastlane::Actions::SentryUploadBuildAction.extract_build_url(output)
        end

        it "reads the URL when the path has spaces and parentheses" do
          url = 'https://test-org.sentry.io/preprod/size/42'
          expect(extract(cli_output("- /Users/me/My App (Prod)/build/App.ipa (#{url})"))).to eq(url)
        end

        it "reads the build URL, not a URL inside the path" do
          url = 'https://test-org.sentry.io/preprod/size/42'
          expect(extract(cli_output("- /tmp/(https://example.com)/App.ipa (#{url})"))).to eq(url)
        end

        it "reads the URL for a Windows path" do
          url = 'https://test-org.sentry.io/preprod/size/42'
          expect(extract(cli_output("- C:/Users/me/build/App.apk (#{url})"))).to eq(url)
        end

        it "reads a self-hosted URL with http and a port" do
          url = 'http://sentry.internal:9000/organizations/test-org/preprod/size/42'
          expect(extract(cli_output("- ./build/App.apk (#{url})"))).to eq(url)
        end

        it "reads a self-hosted URL served under a sub-path" do
          url = 'https://example.com/sentry/organizations/test-org/preprod/size/42'
          expect(extract(cli_output("- ./build/App.apk (#{url})"))).to eq(url)
        end

        # Self-hosted Sentry 25.8.0 to 26.1.x returns /preprod/<project>/<id>.
        it "reads the older /preprod/<project>/ URL" do
          url = 'https://sentry.internal/organizations/test-org/preprod/test-project/42'
          expect(extract(cli_output("- ./build/App.apk (#{url})"))).to eq(url)
        end

        it "returns nil when the URL is not a build URL" do
          expect(extract(cli_output("- ./build/App.ipa (https://test-org.sentry.io/issues/42)"))).to be_nil
        end

        # Sentry CLI v4 prints a markdown table instead; reading it needs its --json output.
        it "returns nil for Sentry CLI v4 table output" do
          output = "| **./build/App.ipa** | https://test-org.sentry.io/preprod/size/42 |"
          expect(extract(output)).to be_nil
        end

        it "returns nil when the URL is styled with ANSI codes" do
          output = cli_output("\e[32m- ./build/App.ipa (https://test-org.sentry.io/preprod/size/42)\e[0m")
          expect(extract(output)).to be_nil
        end

        it "returns nil when the URL is not in parentheses" do
          expect(extract(cli_output("- ./build/App.ipa https://test-org.sentry.io/preprod/size/42"))).to be_nil
        end
      end

      it "uses SharedValues::XCODEBUILD_ARCHIVE as default if xcarchive_path is not provided" do
        require 'fastlane'
        mock_path = './assets/Test.xcarchive'

        # Set the shared value on the correct module BEFORE parsing the lane
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = mock_path

        # Stubs for file checks
        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:exist?).with("").and_return(false)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')
        allow(File).to receive(:extname).with("").and_return('')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project')
        end").runner.execute(:test)
      end

      it "calls sentry-cli with git parameters when provided" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--head-sha", "abc123", "--base-sha", "def456", "--vcs-provider", "github", "--head-repo-name", "test/repo", "--base-repo-name", "test/repo", "--head-ref", "feature", "--base-ref", "main", "--pr-number", "123", "--build-configuration", "Release"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            head_sha: 'abc123',
            base_sha: 'def456',
            vcs_provider: 'github',
            head_repo_name: 'test/repo',
            base_repo_name: 'test/repo',
            head_ref: 'feature',
            base_ref: 'main',
            pr_number: '123',
            build_configuration: 'Release')
        end").runner.execute(:test)
      end

      it "reads git parameters from environment variables when set" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        # Set environment variables
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('SENTRY_HEAD_SHA').and_return('env_abc123')
        allow(ENV).to receive(:[]).with('SENTRY_BASE_SHA').and_return('env_def456')
        allow(ENV).to receive(:[]).with('SENTRY_VCS_PROVIDER').and_return('env_gitlab')
        allow(ENV).to receive(:[]).with('SENTRY_HEAD_REPO_NAME').and_return('env_test/repo')
        allow(ENV).to receive(:[]).with('SENTRY_BASE_REPO_NAME').and_return('env_base/repo')
        allow(ENV).to receive(:[]).with('SENTRY_HEAD_REF').and_return('env_feature')
        allow(ENV).to receive(:[]).with('SENTRY_BASE_REF').and_return('env_main')
        allow(ENV).to receive(:[]).with('SENTRY_PR_NUMBER').and_return('env_456')
        allow(ENV).to receive(:[]).with('SENTRY_BUILD_CONFIGURATION').and_return('env_Debug')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--head-sha", "env_abc123", "--base-sha", "env_def456", "--vcs-provider", "env_gitlab", "--head-repo-name", "env_test/repo", "--base-repo-name", "env_base/repo", "--head-ref", "env_feature", "--base-ref", "env_main", "--pr-number", "env_456", "--build-configuration", "env_Debug"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}')
        end").runner.execute(:test)
      end

      it "prefers explicit parameters over environment variables" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        # Set environment variables
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('SENTRY_HEAD_SHA').and_return('env_should_not_be_used')
        allow(ENV).to receive(:[]).with('SENTRY_BASE_SHA').and_return('env_should_not_be_used')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--head-sha", "explicit_abc123", "--base-sha", "explicit_def456"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            head_sha: 'explicit_abc123',
            base_sha: 'explicit_def456')
        end").runner.execute(:test)
      end

      it "uses mixed explicit parameters and environment variables" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        # Set some environment variables
        allow(ENV).to receive(:[]).and_call_original
        allow(ENV).to receive(:[]).with('SENTRY_VCS_PROVIDER').and_return('env_github')
        allow(ENV).to receive(:[]).with('SENTRY_PR_NUMBER').and_return('env_789')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--head-sha", "explicit_abc123", "--vcs-provider", "env_github", "--pr-number", "env_789"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            head_sha: 'explicit_abc123')
        end").runner.execute(:test)
      end

      it "includes --release-notes if present" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--release-notes", "Fixed bugs"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            release_notes: 'Fixed bugs')
        end").runner.execute(:test)
      end

      it "includes --force-git-metadata when true" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--force-git-metadata"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            force_git_metadata: true)
        end").runner.execute(:test)
      end

      it "includes --no-git-metadata when true" do
        mock_path = './assets/Test.xcarchive'

        allow(File).to receive(:exist?).with(mock_path).and_return(true)
        allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--no-git-metadata"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            xcarchive_path: '#{mock_path}',
            no_git_metadata: true)
        end").runner.execute(:test)
      end

      it "fails when no build path is provided" do
        # Clear the default value from lane context
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil

        # Stub file checks for empty/nil values
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with(nil).and_return(false)
        allow(File).to receive(:exist?).with("").and_return(false)
        allow(File).to receive(:extname).and_call_original
        allow(File).to receive(:extname).with(nil).and_return('')
        allow(File).to receive(:extname).with("").and_return('')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)

        expect do
          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project')
          end").runner.execute(:test)
        end.to raise_error("One of xcarchive_path, apk_path, aab_path, or ipa_path must be provided")
      end

      it "fails when multiple build paths are provided" do
        mock_xcarchive = './assets/Test.xcarchive'
        mock_apk = './assets/Test.apk'

        allow(File).to receive(:exist?).with(mock_xcarchive).and_return(true)
        allow(File).to receive(:exist?).with(mock_apk).and_return(true)
        allow(File).to receive(:extname).with(mock_xcarchive).and_return('.xcarchive')
        allow(File).to receive(:extname).with(mock_apk).and_return('.apk')

        expect do
          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{mock_xcarchive}',
              apk_path: '#{mock_apk}')
          end").runner.execute(:test)
        end.to raise_error(/Unresolved conflict between options/)
      end

      describe "APK upload" do
        it "calls sentry-cli with APK path" do
          mock_apk_path = './assets/Test.apk'

          # Clear default value and stub file checks
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_apk_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_apk_path).and_return('.apk')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              apk_path: '#{mock_apk_path}')
          end").runner.execute(:test)
        end

        it "fails when APK path does not exist" do
          non_existent_path = './assets/NonExistent.apk'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(non_existent_path).and_return(false)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                apk_path: '#{non_existent_path}')
            end").runner.execute(:test)
          end.to raise_error("Could not find APK at path '#{non_existent_path}'")
        end

        it "fails when file is not an APK" do
          invalid_apk_path = './assets/test.zip'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(invalid_apk_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(invalid_apk_path).and_return('.zip')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                apk_path: '#{invalid_apk_path}')
            end").runner.execute(:test)
          end.to raise_error("Path '#{invalid_apk_path}' is not an APK")
        end
      end

      describe "AAB upload" do
        it "calls sentry-cli with AAB path" do
          mock_aab_path = './assets/Test.aab'

          # Clear default value and stub file checks
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_aab_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_aab_path).and_return('.aab')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              aab_path: '#{mock_aab_path}')
          end").runner.execute(:test)
        end

        it "fails when AAB path does not exist" do
          non_existent_path = './assets/NonExistent.aab'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(non_existent_path).and_return(false)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                aab_path: '#{non_existent_path}')
            end").runner.execute(:test)
          end.to raise_error("Could not find AAB at path '#{non_existent_path}'")
        end

        it "fails when file is not an AAB" do
          invalid_aab_path = './assets/test.zip'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(invalid_aab_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(invalid_aab_path).and_return('.zip')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                aab_path: '#{invalid_aab_path}')
            end").runner.execute(:test)
          end.to raise_error("Path '#{invalid_aab_path}' is not an AAB")
        end
      end

      describe "IPA upload" do
        before do
          allow(OS).to receive_messages(mac?: true, host_cpu: 'arm64')
        end

        it "calls sentry-cli with IPA path" do
          mock_ipa_path = './assets/Test.ipa'

          # Clear default value and stub file checks
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}')
          end").runner.execute(:test)
        end

        it "prefers explicit ipa_path over XCODEBUILD_ARCHIVE from SharedValues" do
          mock_ipa_path = './assets/Test.ipa'
          mock_xcarchive_path = './assets/Other.xcarchive'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = mock_xcarchive_path
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_xcarchive_path).and_return(true)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')
          allow(File).to receive(:extname).with(mock_xcarchive_path).and_return('.xcarchive')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli) do |_params, command|
            expect(command[0]).to eq("build")
            expect(command[1]).to eq("upload")
            expect(command[2]).to end_with("Test.ipa")
            true
          end

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}')
          end").runner.execute(:test)
        end

        it "fails when IPA path does not exist" do
          non_existent_path = './assets/NonExistent.ipa'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(non_existent_path).and_return(false)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                ipa_path: '#{non_existent_path}')
            end").runner.execute(:test)
          end.to raise_error("Could not find IPA at path '#{non_existent_path}'")
        end

        it "uploads dSYM files when dsym_path is provided" do
          mock_ipa_path = './assets/Test.ipa'
          mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')
          allow(File).to receive(:extname).with(mock_dsym_path).and_return('.zip')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          call_count = 0
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).at_least(:twice) do |_params, command|
            call_count += 1
            if call_count == 1
              expect(command[0]).to eq("build")
              expect(command[1]).to eq("upload")
              expect(command).to include("--dsym", mock_dsym_path)
            elsif call_count == 2
              expect(command[0]).to eq("debug-files")
              expect(command[1]).to eq("upload")
            end
            true
          end

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}',
              dsym_path: '#{mock_dsym_path}')
          end").runner.execute(:test)
        end

        it "sets SENTRY_BUILD_URL before the dSYM upload" do
          mock_ipa_path = './assets/Test.ipa'
          mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'
          build_url = 'https://test-org.sentry.io/preprod/size/42'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_path).and_return(true)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli) do |_params, command|
            raise "dSYM upload failed" if command[0] == "debug-files"

            "- #{mock_ipa_path} (#{build_url})"
          end

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                ipa_path: '#{mock_ipa_path}',
                dsym_path: '#{mock_dsym_path}')
            end").runner.execute(:test)
          end.to raise_error("dSYM upload failed")

          expect(Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::SENTRY_BUILD_URL]).to eq(build_url)
        end

        it "skips missing dSYM paths" do
          mock_ipa_path = './assets/Test.ipa'
          missing_dsym_path = './assets/Missing.app.dSYM'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(missing_dsym_path).and_return(false)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(FastlaneCore::UI).to receive(:important).with("Skipping missing dSYM path: #{missing_dsym_path}")
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli) do |_params, command|
            expect(command[0]).to eq("build")
            expect(command[1]).to eq("upload")
            expect(command).not_to include("--dsym")
            true
          end

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}',
              dsym_path: '#{missing_dsym_path}')
          end").runner.execute(:test)
        end

        it "does not include dSYMs in IPA build uploads on x86_64" do
          mock_ipa_path = './assets/Test.ipa'
          mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(OS).to receive(:host_cpu).and_return('x86_64')
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", a_string_ending_with("/assets/Test.ipa")]
          ).ordered.and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["debug-files", "upload", a_string_ending_with("/assets/SwiftExample.app.dSYM.zip"), "--type", "dsym"]
          ).ordered.and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}',
              dsym_path: '#{mock_dsym_path}')
          end").runner.execute(:test)
        end

        it "forwards dSYM bundle and directory paths unchanged in IPA build uploads" do
          mock_ipa_path = './assets/Test.ipa'
          mock_dsym_bundle = './assets/Test.app.dSYM'
          mock_dsym_directory = './assets/dSYMs'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_bundle).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_directory).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            [
              "build",
              "upload",
              a_string_ending_with("/assets/Test.ipa"),
              "--dsym",
              mock_dsym_bundle,
              "--dsym",
              mock_dsym_directory
            ]
          ).ordered.and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["debug-files", "upload", a_string_ending_with("/assets/Test.app.dSYM"), "--type", "dsym"]
          ).ordered.and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["debug-files", "upload", a_string_ending_with("/assets/dSYMs"), "--type", "dsym"]
          ).ordered.and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}',
              dsym_path: ['#{mock_dsym_bundle}', '#{mock_dsym_directory}'])
          end").runner.execute(:test)
        end

        it "uploads dSYM from DSYM_OUTPUT_PATH when dsym_path not specified" do
          mock_ipa_path = './assets/Test.ipa'
          mock_dsym_path = './assets/SwiftExample.app.dSYM.zip'

          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::DSYM_OUTPUT_PATH] = mock_dsym_path
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(mock_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(mock_dsym_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(mock_ipa_path).and_return('.ipa')
          allow(File).to receive(:extname).with(mock_dsym_path).and_return('.zip')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          call_count = 0
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).at_least(:twice) do |_params, command|
            call_count += 1
            if call_count == 1
              expect(command[0]).to eq("build")
              expect(command[1]).to eq("upload")
            elsif call_count == 2
              expect(command[0]).to eq("debug-files")
              expect(command[1]).to eq("upload")
            end
            true
          end

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              ipa_path: '#{mock_ipa_path}')
          end").runner.execute(:test)
        end

        it "fails when file is not an IPA" do
          invalid_ipa_path = './assets/test.zip'

          # Clear default value
          Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
          allow(File).to receive(:exist?).and_call_original
          allow(File).to receive(:exist?).with(invalid_ipa_path).and_return(true)
          allow(File).to receive(:exist?).with(nil).and_return(false)
          allow(File).to receive(:extname).and_call_original
          allow(File).to receive(:extname).with(invalid_ipa_path).and_return('.zip')
          allow(File).to receive(:extname).with(nil).and_return('')

          expect do
            described_class.new.parse("lane :test do
              sentry_upload_build(
                auth_token: 'test-token',
                org_slug: 'test-org',
                project_slug: 'test-project',
                ipa_path: '#{invalid_ipa_path}')
            end").runner.execute(:test)
          end.to raise_error("Path '#{invalid_ipa_path}' is not an IPA")
        end
      end

      it "calls sentry-cli with git parameters when using APK" do
        mock_apk_path = './assets/Test.apk'

        # Clear default value and stub file checks
        Fastlane::Actions.lane_context[Fastlane::Actions::SharedValues::XCODEBUILD_ARCHIVE] = nil
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with(mock_apk_path).and_return(true)
        allow(File).to receive(:exist?).with(nil).and_return(false)
        allow(File).to receive(:extname).and_call_original
        allow(File).to receive(:extname).with(mock_apk_path).and_return('.apk')
        allow(File).to receive(:extname).with(nil).and_return('')

        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
          anything,
          ["build", "upload", anything, "--head-sha", "abc123", "--base-sha", "def456"]
        ).and_return(true)

        described_class.new.parse("lane :test do
          sentry_upload_build(
            auth_token: 'test-token',
            org_slug: 'test-org',
            project_slug: 'test-project',
            apk_path: '#{mock_apk_path}',
            head_sha: 'abc123',
            base_sha: 'def456')
        end").runner.execute(:test)
      end

      describe "install_groups parameter" do
        it "includes single install group as string" do
          mock_path = './assets/Test.xcarchive'

          allow(File).to receive(:exist?).with(mock_path).and_return(true)
          allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything, "--install-group", "beta"]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{mock_path}',
              install_groups: 'beta')
          end").runner.execute(:test)
        end

        it "includes multiple install groups as array" do
          mock_path = './assets/Test.xcarchive'

          allow(File).to receive(:exist?).with(mock_path).and_return(true)
          allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything, "--install-group", "beta", "--install-group", "internal"]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{mock_path}',
              install_groups: ['beta', 'internal'])
          end").runner.execute(:test)
        end

        it "filters out empty strings from install groups" do
          mock_path = './assets/Test.xcarchive'

          allow(File).to receive(:exist?).with(mock_path).and_return(true)
          allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything, "--install-group", "beta", "--install-group", "internal"]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{mock_path}',
              install_groups: ['beta', '', 'internal', '  '])
          end").runner.execute(:test)
        end

        it "works with install groups and other git parameters" do
          mock_path = './assets/Test.xcarchive'

          allow(File).to receive(:exist?).with(mock_path).and_return(true)
          allow(File).to receive(:extname).with(mock_path).and_return('.xcarchive')

          expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
          expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(
            anything,
            ["build", "upload", anything, "--head-sha", "abc123", "--install-group", "beta", "--install-group", "internal"]
          ).and_return(true)

          described_class.new.parse("lane :test do
            sentry_upload_build(
              auth_token: 'test-token',
              org_slug: 'test-org',
              project_slug: 'test-project',
              xcarchive_path: '#{mock_path}',
              head_sha: 'abc123',
              install_groups: ['beta', 'internal'])
          end").runner.execute(:test)
        end
      end
    end
  end
end
