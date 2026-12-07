describe Fastlane do
  describe Fastlane::FastFile do
    describe "upload_sourcemap" do
      it "fails with invalid sourcemap path" do
        sourcemap_path = File.absolute_path './assets/this_does_not_exist.js.map'
        expect do
          described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              sourcemap: '#{sourcemap_path}')
          end").runner.execute(:test)
        end.to raise_error("Could not find sourcemap at path '#{sourcemap_path}'")
      end

      it "does not require dist to be specified" do
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "app.idf@1.0", "--no-rewrite", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "accepts app_identifier" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "app.idf@1.0", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "accepts build" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0+123", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              build: '123')
        end").runner.execute(:test)
      end

      it "uses input value for strip_prefix" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "app.idf@1.0", "--no-rewrite", "--strip-prefix", "/Users/get-sentry/semtry-fastlane-plugin", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              app_identifier: 'app.idf',
              strip_prefix: '/Users/get-sentry/semtry-fastlane-plugin',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "accepts strip_common_prefix" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "app.idf@1.0", "--no-rewrite", "--strip-common-prefix", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              strip_common_prefix: true,
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "does not prepend strip_common_prefix if not specified" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "app.idf@1.0", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "does not prepend app_identifier if not specified" do
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map')
        end").runner.execute(:test)
      end

      it "default --no-rewrite is omitted when 'rewrite' is specified" do
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.map',
              rewrite: true)
        end").runner.execute(:test)
      end

      it "accepts multiple source maps as an array" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1.bundle,1.bundle.map}", "--release", "app.idf@1.0", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.bundle").and_return(true)
        allow(File).to receive(:exist?).with("1.bundle.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: ['1.bundle', '1.bundle.map'],
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "accepts multiple source maps as a comma-separated string" do
        allow(CredentialsManager::AppfileConfig).to receive(:try_fetch_value).with(:app_identifier).and_return(false)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1.bundle,1.bundle.map}", "--release", "app.idf@1.0", "--no-rewrite", "--dist", "dem", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.bundle").and_return(true)
        allow(File).to receive(:exist?).with("1.bundle.map").and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              dist: 'dem',
              sourcemap: '1.bundle,1.bundle.map',
              app_identifier: 'app.idf')
        end").runner.execute(:test)
      end

      it "warns that url_suffix is ignored" do
        expect(Fastlane::UI).to receive(:important).with("`url_suffix` has no equivalent in Sentry CLI v4, so it is ignored.")
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              url_suffix: '.map')
        end").runner.execute(:test)
      end

      it "warns that note is ignored" do
        expect(Fastlane::UI).to receive(:important).with("`note` has no equivalent in Sentry CLI v4, so it is ignored.")
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              note: 'Build from CI')
        end").runner.execute(:test)
      end

      it "warns that validate is ignored" do
        expect(Fastlane::UI).to receive(:important).with("`validate` has no equivalent in Sentry CLI v4, so it is ignored.")
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              validate: true)
        end").runner.execute(:test)
      end

      it "includes --wait when true" do
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              wait: true)
        end").runner.execute(:test)
      end

      it "includes --wait=<seconds> for wait_for" do
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--wait=60", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              wait_for: 60)
        end").runner.execute(:test)
      end

      it "warns that strict is ignored" do
        expect(Fastlane::UI).to receive(:important).with("`strict` has no equivalent in Sentry CLI v4, so it is ignored.")
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        allow(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js", "--ext", "cjs", "--ext", "mjs", "--ext", "jsbundle", "--ext", "bundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              org_slug: 'some_org',
              auth_token: 'something123',
              project_slug: 'some_project',
              version: '1.0',
              sourcemap: '1.map',
              strict: true)
        end").runner.execute(:test)
      end

      it "passes a directory as it is" do
        directory = File.expand_path('../assets', __dir__)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", directory, "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              version: '1.0',
              sourcemap: '#{directory}',
              ext: 'js')
        end").runner.execute(:test)
      end

      it "uploads files in different directories separately" do
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("a/main.jsbundle").and_return(true)
        allow(File).to receive(:exist?).with("b/main.jsbundle.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "a/{main.jsbundle,main.jsbundle.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "jsbundle"]).and_return(true)
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "b/{main.jsbundle,main.jsbundle.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "jsbundle"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              version: '1.0',
              sourcemap: ['a/main.jsbundle', 'b/main.jsbundle.map'],
              ext: 'jsbundle')
        end").runner.execute(:test)
      end

      it "warns that debug_id_reference is ignored" do
        allow(File).to receive(:exist?).and_call_original
        allow(File).to receive(:exist?).with("1.map").and_return(true)
        allow(Fastlane::Helper::SentryConfig).to receive(:parse_api_params).and_return(true)
        expect(Fastlane::UI).to receive(:important).with("`debug_id_reference` is what Sentry CLI v4 always does, so it is ignored.")
        expect(Fastlane::Helper::SentryHelper).to receive(:call_sentry_cli).with(anything, ["sourcemap", "upload", "./{1,1.map}", "--release", "1.0", "--no-rewrite", "--no-wait", "--ext", "js"]).and_return(true)

        described_class.new.parse("lane :test do
            sentry_upload_sourcemap(
              version: '1.0',
              sourcemap: '1.map',
              ext: 'js',
              debug_id_reference: true)
        end").runner.execute(:test)
      end
    end
  end
end
