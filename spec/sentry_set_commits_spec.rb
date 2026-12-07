describe Fastlane do
  describe Fastlane::FastFile do
    describe "set commits" do
      it "accepts app_identifier" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "app.idf@1.0", "--local"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "accepts build" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0+123", "--local"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              build: '123')
        end").runner.execute(:test)
      end

      it "does not prepend app_identifier if not specified" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0')
        end").runner.execute(:test)
      end

      it "includes --auto when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--auto"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              auto: true)
        end").runner.execute(:test)
      end

      it "omits --auto when not present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0')
        end").runner.execute(:test)
      end

      it "omits --auto when false" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              auto: false)
        end").runner.execute(:test)
      end

      it "includes --clear when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--clear"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              clear: true)
        end").runner.execute(:test)
      end

      it "omits --clear when not present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0')
        end").runner.execute(:test)
      end

      it "omits --clear when false" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              clear: false)
        end").runner.execute(:test)
      end

      it "includes --commit when given" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--commit", "abc"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              commit: 'abc')
        end").runner.execute(:test)
      end

      it "omits --commit when not not given" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0')
        end").runner.execute(:test)
      end

      it "warns that ignore_missing is ignored" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::UI).to receive(:important).with("`ignore_missing` has no equivalent in Sentry CLI v4, so it is ignored.")
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              ignore_missing: true)
        end").runner.execute(:test)
      end

      it "defaults to --local when no mode is given" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0')
        end").runner.execute(:test)
      end

      it "does not warn when ignore_missing is false" do
        expect(Fastlane::UI).not_to receive(:important)
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)
        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              ignore_missing: false)
        end").runner.execute(:test)
      end

      it "includes --local when true" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              local: true)
        end").runner.execute(:test)
      end

      it "includes --initial-depth if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "set-commits", "1.0", "--local", "--initial-depth", 50]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_set_commits(
              version: '1.0',
              initial_depth: 50)
        end").runner.execute(:test)
      end
    end
  end
end
