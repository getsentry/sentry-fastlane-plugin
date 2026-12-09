require 'digest'
require 'fileutils'
require 'json'
require 'net/http'
require 'os'
require 'shellwords'
require 'zlib'

module Fastlane
  module Helper
    class SentryHelper
      # The pinned Sentry CLI version and the SHA-256 of each download, updated by script/update-cli.ps1.
      CLI_CONFIG = JSON.parse(File.read(File.expand_path('../sentry-cli.json', __dir__)))
      CLI_DOWNLOAD_URL = 'https://downloads.sentry-cdn.com/sentry-cli'

      def self.find_and_check_sentry_cli_path!(params)
        sentry_cli_path = params[:sentry_cli_path]
        return self.downloaded_sentry_cli_path if sentry_cli_path.nil?

        sentry_cli_version = self.sentry_cli_version(sentry_cli_path)
        if sentry_cli_version < self.pinned_sentry_cli_version
          UI.user_error!("#{sentry_cli_path} is Sentry CLI #{sentry_cli_version}, but this plugin needs Sentry CLI #{self.pinned_sentry_cli_version} or later. Upgrade it, or remove `sentry_cli_path` to let the plugin download Sentry CLI. Use fastlane-plugin-sentry 2.x for sentry-cli 3.")
        end

        UI.success("Using Sentry CLI #{sentry_cli_version}")
        sentry_cli_path
      end

      def self.call_sentry_cli(params, sub_command)
        sentry_path = self.find_and_check_sentry_cli_path!(params)
        command = [sentry_path] + sub_command.map(&:to_s)
        UI.message "Starting Sentry CLI..."
        require 'open3'

        if FastlaneCore::Globals.verbose?
          UI.command(command.map { |arg| Shellwords.escape(arg) }.join(" "))
        end

        env = {
          'SENTRY_PIPELINE' => "sentry-fastlane-plugin/#{Fastlane::Sentry::VERSION}",
          'SENTRY_CLI_NO_UPDATE_CHECK' => '1'
        }
        Open3.popen3(env, *command) do |stdin, stdout, stderr, status_thread|
          out_reader = Thread.new do
            output = []

            stdout.each_line do |line|
              l = line.strip!
              UI.message(l)
              output << l
            end

            output.join
          end

          err_reader = Thread.new do
            stderr.each_line do |line|
              UI.message(line.strip!)
            end
          end

          unless status_thread.value.success?
            UI.user_error!('Error while calling Sentry CLI')
          end

          err_reader.join
          out_reader.value
        end
      end

      def self.sentry_cli_version(sentry_cli_path)
        Gem::Version.new(`#{sentry_cli_path} --version`.scan(/(?:\d+\.?){3}/).first)
      end

      def self.pinned_sentry_cli_version
        Gem::Version.new(CLI_CONFIG['version'])
      end

      # Sentry CLI v4 waits for uploads to be processed by default in CI. Keep v3's default of not waiting.
      def self.wait_args(params)
        if !params[:wait_for].nil?
          params[:wait_for].to_i.zero? ? ['--no-wait'] : ["--wait=#{params[:wait_for]}"]
        elsif params[:wait]
          ['--wait']
        else
          ['--no-wait']
        end
      end

      # Sentry CLI v4 takes a release as `[<org>/]<version>`, so a version with a slash needs the org.
      def self.release_arg(params, version)
        params[:org_slug].to_s.empty? ? version : "#{params[:org_slug]}/#{version}"
      end

      # Sentry CLI v4 takes ISO 8601 times, where v3 also took Unix timestamps.
      def self.iso8601(time)
        time.to_s.match?(/\A\d+\z/) ? Time.at(time.to_i).utc.strftime('%Y-%m-%dT%H:%M:%SZ') : time.to_s
      end

      def self.warn_ignored_params(params, keys, reason = 'has no equivalent in Sentry CLI v4')
        keys.each do |key|
          UI.important("`#{key}` #{reason}, so it is ignored.") if params[key]
        end
      end

      def self.downloaded_sentry_cli_path
        file = self.sentry_cli_download_file
        path = File.join(self.sentry_cli_cache_dir, File.basename(file, '.gz'))
        self.download_sentry_cli(file, path) unless File.exist?(path)
        UI.success("Using Sentry CLI #{CLI_CONFIG['version']}")
        path
      end

      def self.sentry_cli_download_file
        platform = if OS.mac?
                     'darwin'
                   elsif OS.windows?
                     'windows'
                   elsif OS.linux?
                     'linux'
                   end
        arch = case OS.host_cpu
               when /\A(x86_64|x64|amd64)\z/i then 'x64'
               when /\A(arm64|aarch64)\z/i then 'arm64'
               end
        musl = platform == 'linux' && RbConfig::CONFIG['host_os'].include?('musl') ? '-musl' : ''
        exe = platform == 'windows' ? '.exe' : ''
        file = "sentry-#{platform}-#{arch}#{musl}#{exe}.gz"
        unless platform && arch && CLI_CONFIG['files'].key?(file)
          UI.user_error!("Sentry CLI has no build for #{RbConfig::CONFIG['host']}. Set `sentry_cli_path` to a Sentry CLI #{CLI_CONFIG['version']} binary.")
        end
        file
      end

      def self.sentry_cli_cache_dir
        cache_home = ENV['XDG_CACHE_HOME'].to_s.empty? ? File.join(Dir.home, '.cache') : ENV.fetch('XDG_CACHE_HOME')
        File.join(cache_home, 'fastlane-plugin-sentry', 'sentry-cli', CLI_CONFIG['version'])
      end

      # Downloads the gzipped binary next to `path`, checks it against the pinned SHA-256, and moves it into place
      # only then, so that an interrupted or concurrent download never leaves a broken binary at `path`.
      def self.download_sentry_cli(file, path)
        url = "#{CLI_DOWNLOAD_URL}/#{CLI_CONFIG['version']}/#{file}"
        UI.message("Downloading Sentry CLI #{CLI_CONFIG['version']} from #{url}")
        FileUtils.mkdir_p(File.dirname(path))
        tmp_path = "#{path}.#{Process.pid}.tmp"
        gz_path = "#{tmp_path}.gz"
        begin
          sha256 = self.download(url, gz_path)
          unless sha256 == CLI_CONFIG['files'][file]
            UI.user_error!("Downloaded #{url} has SHA-256 #{sha256}, expected #{CLI_CONFIG['files'][file]}.")
          end

          Zlib::GzipReader.open(gz_path) do |gz|
            File.open(tmp_path, 'wb') { |out| IO.copy_stream(gz, out) }
          end
          File.chmod(0o755, tmp_path)
          File.rename(tmp_path, path)
        ensure
          FileUtils.rm_f([tmp_path, gz_path])
        end
      end

      def self.download(url, path)
        uri = URI(url)
        digest = Digest::SHA256.new
        File.open(path, 'wb') do |out|
          Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 30, read_timeout: 60) do |http|
            http.request_get(uri.request_uri) do |response|
              UI.user_error!("Downloading #{url} failed with HTTP #{response.code}.") unless response.kind_of?(Net::HTTPSuccess)

              response.read_body do |chunk|
                digest << chunk
                out.write(chunk)
              end
            end
          end
        end
        digest.hexdigest
      rescue SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError => e
        UI.user_error!("Could not download Sentry CLI from #{url}: #{e.message}. Set `sentry_cli_path` to a Sentry CLI #{CLI_CONFIG['version']} binary to skip the download.")
      end
    end
  end
end
