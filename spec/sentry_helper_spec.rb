require 'tmpdir'

describe Fastlane::Helper::SentryHelper do
  describe "call_sentry_cli" do
    it "runs the cli path resolved by find_and_check_sentry_cli_path! without a shell" do
      options = {}
      expect(described_class).to receive(:find_and_check_sentry_cli_path!).with(options).and_return('path')
      expect(Open3).to receive(:popen3).with({ 'SENTRY_PIPELINE' => "sentry-fastlane-plugin/#{Fastlane::Sentry::VERSION}", 'SENTRY_CLI_NO_UPDATE_CHECK' => '1' }, 'path', 'subcommand', './{a b,a b.map}', '60')

      described_class.call_sentry_cli(options, ["subcommand", "./{a b,a b.map}", 60])
    end
  end

  describe "find_and_check_sentry_cli_path!" do
    it "uses sentry_cli_path when it is at least the pinned version" do
      expect(described_class).to receive(:`).with("path --version").and_return("#{described_class::CLI_CONFIG['version']}\n")

      expect(described_class.find_and_check_sentry_cli_path!({ sentry_cli_path: 'path' })).to eq('path')
    end

    it "rejects sentry-cli v3" do
      expect(described_class).to receive(:`).with("path --version").and_return("sentry-cli 3.8.3\n")

      expect do
        described_class.find_and_check_sentry_cli_path!({ sentry_cli_path: 'path' })
      end.to raise_error(/path is Sentry CLI 3.8.3, but this plugin needs Sentry CLI .* Use fastlane-plugin-sentry 2.x for sentry-cli 3./)
    end

    it "downloads Sentry CLI without sentry_cli_path" do
      expect(described_class).to receive(:downloaded_sentry_cli_path).and_return('downloaded')

      expect(described_class.find_and_check_sentry_cli_path!({})).to eq('downloaded')
    end
  end

  describe "sentry_cli_download_file" do
    def stub_host(mac: false, windows: false, linux: false, cpu: 'x86_64', host_os: 'linux-gnu')
      allow(OS).to receive_messages(mac?: mac, windows?: windows, linux?: linux, host_cpu: cpu)
      allow(RbConfig::CONFIG).to receive(:[]).and_call_original
      allow(RbConfig::CONFIG).to receive(:[]).with('host_os').and_return(host_os)
    end

    it "macOS arm64" do
      stub_host(mac: true, cpu: 'arm64', host_os: 'darwin24')
      expect(described_class.sentry_cli_download_file).to eq('sentry-darwin-arm64.gz')
    end

    it "macOS x64" do
      stub_host(mac: true, cpu: 'x86_64', host_os: 'darwin24')
      expect(described_class.sentry_cli_download_file).to eq('sentry-darwin-x64.gz')
    end

    it "Linux x64" do
      stub_host(linux: true)
      expect(described_class.sentry_cli_download_file).to eq('sentry-linux-x64.gz')
    end

    it "Linux arm64 with musl" do
      stub_host(linux: true, cpu: 'aarch64', host_os: 'linux-musl')
      expect(described_class.sentry_cli_download_file).to eq('sentry-linux-arm64-musl.gz')
    end

    it "Windows x64" do
      stub_host(windows: true, cpu: 'x64', host_os: 'mingw32')
      expect(described_class.sentry_cli_download_file).to eq('sentry-windows-x64.exe.gz')
    end

    it "fails on 32-bit hosts" do
      stub_host(linux: true, cpu: 'i686')
      expect { described_class.sentry_cli_download_file }.to raise_error(/Sentry CLI has no build for .*Set `sentry_cli_path`/)
    end
  end

  describe "downloaded_sentry_cli_path" do
    it "uses the cached binary" do
      Dir.mktmpdir do |dir|
        path = File.join(dir, 'sentry-linux-x64')
        File.write(path, '')
        allow(described_class).to receive_messages(sentry_cli_download_file: 'sentry-linux-x64.gz', sentry_cli_cache_dir: dir)
        expect(described_class).not_to receive(:download_sentry_cli)

        expect(described_class.downloaded_sentry_cli_path).to eq(path)
      end
    end

    it "downloads a missing binary into the cache" do
      Dir.mktmpdir do |dir|
        path = File.join(dir, 'sentry-linux-x64')
        allow(described_class).to receive_messages(sentry_cli_download_file: 'sentry-linux-x64.gz', sentry_cli_cache_dir: dir)
        expect(described_class).to receive(:download_sentry_cli).with('sentry-linux-x64.gz', path)

        expect(described_class.downloaded_sentry_cli_path).to eq(path)
      end
    end
  end

  describe "download_sentry_cli" do
    def stub_download(content)
      gz = Zlib.gzip(content)
      stub_const("#{described_class}::CLI_CONFIG", { 'version' => '4.6.0', 'files' => { 'sentry-linux-x64.gz' => Digest::SHA256.hexdigest(gz) } })
      expect(described_class).to receive(:download).with('https://downloads.sentry-cdn.com/sentry-cli/4.6.0/sentry-linux-x64.gz', anything) do |_url, gz_path|
        File.binwrite(gz_path, gz)
        Digest::SHA256.hexdigest(gz)
      end
    end

    it "unpacks an executable binary that matches the pinned SHA-256" do
      Dir.mktmpdir do |dir|
        path = File.join(dir, 'cache', 'sentry-linux-x64')
        stub_download('binary')

        described_class.download_sentry_cli('sentry-linux-x64.gz', path)

        expect(File.binread(path)).to eq('binary')
        expect(File.executable?(path)).to be(true)
        expect(Dir.children(File.dirname(path))).to eq(['sentry-linux-x64'])
      end
    end

    it "keeps nothing when the SHA-256 does not match" do
      Dir.mktmpdir do |dir|
        path = File.join(dir, 'sentry-linux-x64')
        stub_download('binary')
        described_class::CLI_CONFIG['files']['sentry-linux-x64.gz'] = 'other'

        expect { described_class.download_sentry_cli('sentry-linux-x64.gz', path) }.to raise_error(/has SHA-256 .*, expected other/)
        expect(Dir.children(dir)).to be_empty
      end
    end
  end

  describe "wait_args" do
    it "does not wait by default" do
      expect(described_class.wait_args({})).to eq(['--no-wait'])
    end

    it "waits with wait" do
      expect(described_class.wait_args({ wait: true })).to eq(['--wait'])
    end

    it "waits up to wait_for seconds" do
      expect(described_class.wait_args({ wait: true, wait_for: 60 })).to eq(['--wait=60'])
    end

    it "does not wait for a zero wait_for" do
      expect(described_class.wait_args({ wait_for: 0 })).to eq(['--no-wait'])
    end
  end

  describe "release_arg" do
    it "prefixes the version with org_slug" do
      expect(described_class.release_arg({ org_slug: 'org' }, 'feature/1.0')).to eq('org/feature/1.0')
    end

    it "passes the version alone without org_slug" do
      expect(described_class.release_arg({}, '1.0')).to eq('1.0')
    end
  end

  describe "iso8601" do
    it "converts unix timestamps" do
      expect(described_class.iso8601(1622630647)).to eq('2021-06-02T10:44:07Z')
      expect(described_class.iso8601('1622630647')).to eq('2021-06-02T10:44:07Z')
    end

    it "passes other times on" do
      expect(described_class.iso8601('2021-06-02T10:44:07+02:00')).to eq('2021-06-02T10:44:07+02:00')
    end
  end
end
