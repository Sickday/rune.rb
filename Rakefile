require 'rubygems'
require 'rake/testtask'
require 'bundler/setup'
require 'rspec/core/rake_task'

namespace :rune do
  task :init do
    require_relative 'lib/rune'

    Signal.trap('INT') { Rune.controller.stop }
    Signal.trap('TERM') { Rune.controller.stop }

    Rune.controller.prepare
  end

  desc 'Starts an instance of the debug console.'
  task debug: %i[rune:init] do
    require 'pry-coolline'

    Pry.start
  end

  desc 'Starts an instance of the game server.'
  task game_server: %i[rune:init] do
    Signal.trap('INT') { Rune.controller.stop }
    Signal.trap('TERM') { Rune.controller.stop }

    Rune.controller.prepare

    loop do
      Rune::Network.service['server.game.instance'].listen
      Rune::Network.service['server.jaggrab.instance'].listen
      Rune::Game.service['game.world'].process
    end
  end

  desc 'Clears logs from the "data/log/" directory'
  task :clear_logs do
    Dir.glob('data/logs/*').each do |file|
      puts "Removing Log #{file}"
      File.delete(file)
    end
    puts 'Cleared logs.'
  end
end

namespace :database do
  task :seed_profiles do
    require_relative 'lib/rune'

    Rune::Database::Seeders::PlayerProfile.seed(10)
  end
end

namespace :rsa do
  OUTPUT_DIR = "data/priv"
  KEY_SIZE = 0x400 # We can't go higher than this unfortunately :(

  task :generate do
    require 'openssl'

    pkey = OpenSSL::PKey::RSA.new(KEY_SIZE)

    FileUtils.mkdir_p(OUTPUT_DIR) unless Dir.exist?(OUTPUT_DIR)
    File.binwrite("#{OUTPUT_DIR}/server.pem", pkey.to_pem)
    File.binwrite("#{OUTPUT_DIR}/client.key", "#{pkey.n}\n#{pkey.e}\n")

    puts "Generated key:\nmodulus=#{pkey.n}\nexponent=#{pkey.e}"
  end

  task :clear do
    if Dir.exist?(OUTPUT_DIR)
      FileUtils.rm_rf(OUTPUT_DIR)
    end

    puts 'Cleared RSA directories.'
  end
end

namespace :test do

  desc 'Runs all tests in the "test/" folder using Minitest.'
  Rake::TestTask.new(:minitest) do |t|
    files = FileList['test/*']
    files.delete('test/test_helper.rb')
    t.libs << 'test'
    t.test_files = files
    t.verbose = true
  end

  desc 'Runs all specs in the "spec/" folder using RSpec.'
  RSpec::Core::RakeTask.new(:rspec)
end
