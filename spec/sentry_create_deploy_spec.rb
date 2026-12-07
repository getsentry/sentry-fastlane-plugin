describe Fastlane do
  describe Fastlane::FastFile do
    describe "create deploy" do
      it "accepts app_identifier" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "app.idf@1.0", "staging"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              app_identifier: 'app.idf',
              env: 'staging')
        end").runner.execute(:test)
      end

      it "accepts build" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0+123", "staging"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              build: '123',
              env: 'staging')
        end").runner.execute(:test)
      end

      it "does not prepend app_identifier if not specified" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging')
        end").runner.execute(:test)
      end

      it "passes name as a positional argument" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "fixture-name"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              name: 'fixture-name')
        end").runner.execute(:test)
      end

      it "includes --url if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--url", "http://www.sentry.io"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              deploy_url: 'http://www.sentry.io')
        end").runner.execute(:test)
      end

      it "converts unix timestamps in --started and --finished to ISO 8601" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--started", "2021-06-02T10:44:07Z", "--finished", "2021-06-02T10:45:00Z"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              started: 1622630647,
              finished: 1622630700)
        end").runner.execute(:test)
      end

      it "includes --started if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--started", "2021-06-02T10:44:07Z"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              started: 1622630647)
        end").runner.execute(:test)
      end

      it "includes --finished if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--finished", "2021-06-02T10:45:00Z"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              finished: 1622630700)
        end").runner.execute(:test)
      end

      it "includes --time if present" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--time", 180]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              time: 180)
        end").runner.execute(:test)
      end

      it "passes ISO 8601 times in --started and --finished on" do
        expect(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["release", "deploy", "1.0", "staging", "--started", "2021-06-02T10:44:07Z", "--finished", "2021-06-02T10:45:00Z"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_create_deploy(
              version: '1.0',
              env: 'staging',
              started: '2021-06-02T10:44:07Z',
              finished: '2021-06-02T10:45:00Z')
        end").runner.execute(:test)
      end
    end
  end
end
