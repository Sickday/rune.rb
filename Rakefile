require 'rubygems'
require 'rake/testtask'
require 'bundler/setup'
require 'rspec/core/rake_task'


namespace :rune do
  task :init do
    require_relative 'lib/rune'
  end

  desc 'Starts an instance of the debug console.'
  task debug: %i[rune:init] do
    Pry.start
  end

  desc 'Starts and instance of the update server.'
  task update_server: %i[rune:init] do
    Signal.trap('INT') { Rune::Cache.service.stop }
    Signal.trap('TERM') { Rune::Cache.service.stop }

    Rune::Cache.service.prepare
    Rune::Cache.service.start
  end

  desc 'Starts an instance of the game server.'
  task game_server: %i[rune:init] do
    Signal.trap('INT') { Rune.controller.stop }
    Signal.trap('TERM') { Rune.controller.stop }

    Rune.controller.prepare

    loop do
      Rune::Network.service['server.instance'].listen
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
