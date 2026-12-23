# frozen_string_literal: true

require 'bundler/setup'
require 'fileutils'
require 'rspec'
require 'socket'
require 'timeout'
require 'tmpdir'

RSpec.describe 'Logging in' do
  root = File.expand_path('../..', __dir__)

  before do |example|
    @dir = Dir.mktmpdir('rune-smoke')
    @output = File.join(@dir, 'server.log')
    FileUtils.mkdir_p(File.join(@dir, 'cache/317'))
    %w[dat idx0].each { |ext| FileUtils.touch(File.join(@dir, "cache/317/main_file_cache.#{ext}")) }
    FileUtils.cp(File.join(root, 'database/schema/sqlite3.sqlite'), File.join(@dir, 'players.sqlite'))

    @game_port, jaggrab_port = free_ports(2)
    env = {
      'GAME_HOST' => '127.0.0.1', 'GAME_PORT' => @game_port.to_s,
      'JAGGRAB_HOST' => '127.0.0.1', 'JAGGRAB_PORT' => jaggrab_port.to_s,
      'CACHE_PATH' => File.join(@dir, 'cache'), 'TARGET_VERSION' => '317',
      'RRB_DB_ADAPTER' => 'sqlite', 'RRB_DB_FILE' => File.join(@dir, 'players.sqlite')
    }.merge(example.metadata.fetch(:env, {}))
    @pid = Process.spawn(env, 'bundle', 'exec', 'rake', 'rune:game_server', chdir: root, out: @output, err: %i[child out])
    wait_for_boot
  end

  after do
    if @pid && running?
      Process.kill(:KILL, @pid)
      Process.wait(@pid)
    end
    FileUtils.remove_entry(@dir) if @dir
  end

  def free_ports(count)
    servers = Array.new(count) { TCPServer.new('127.0.0.1', 0) }
    servers.map { |server| server.addr[1] }
  ensure
    servers&.each(&:close)
  end

  def running?
    @status ||= Process.wait2(@pid, Process::WNOHANG)&.last
    @status.nil?
  end

  def wait_for_boot
    Timeout.timeout(20) do
      until File.read(@output).include?('packet decoders')
        raise "The server exited while starting:\n#{File.read(@output)}" unless running?

        sleep 0.05
      end
    end
  end

  def login(username, password)
    socket = TCPSocket.new('127.0.0.1', @game_port)
    socket.write([14, 0].pack('CC'))
    server_seed = read(socket, 17).unpack1('@9Q>')

    block = [10, 1, 2, server_seed >> 32, server_seed & 0xFFFFFFFF, 0].pack('CN5') + "#{username}\n#{password}\n"
    header = [16, block.bytesize + 40, 255, 317, 0].pack('CCCnC')
    checksums = "\0" * 36
    socket.write(header + checksums + block)

    [read(socket, 1).ord, socket]
  end

  def join(username)
    code, socket = login(username, 'password')
    expect(code).to eq(2)
    low, high = read(socket, 6).unpack('@4CC')
    [((low - 128) & 0xFF) | high << 8, socket]
  end

  def read(socket, length)
    Timeout.timeout(5) { socket.read(length) } || raise("Connection closed. Server output:\n#{File.read(@output)}")
  end

  it 'lets a new player into the game' do
    code, socket = login('smoketest', 'password')
    expect(code).to eq(2)
    expect(read(socket, 2).unpack('CC')).to eq([0, 0])
    expect(read(socket, 1).ord).to eq(249)
  end

  it 'turns away a password that is too short' do
    code, = login('smoketest', 'abc')
    expect(code).to eq(3)
  end

  it 'lets a player drop and log back in' do
    code, socket = login('smoketest', 'password')
    expect(code).to eq(2)

    socket.close
    sleep 1
    expect(running?).to be(true), -> { "The server crashed:\n#{File.read(@output)[/^\S*(?:Errno|Error).*/]}" }

    expect(File.read(@output)).to include('Released Context for Smoketest')

    code, socket = login('smoketest', 'password')
    expect(code).to eq(2)
    sleep 1
    socket.read_nonblock(65_536)
    expect(read(socket, 1).ord).to eq(81)
  end

  it 'gives every player their own slot and reuses the ones that free up' do
    players = %w[alice bobby carol].map { |name| join(name) }
    expect(players.map(&:first)).to eq([0, 1, 2])

    players.first.last.close
    sleep 1
    players += %w[erin frank].map { |name| join(name) }
    expect(players.last(2).map(&:first)).to eq([0, 3])
  end

  it 'turns players away when the world is full', env: { 'RRB_GAME_MAX_CONTEXTS' => '2' } do
    players = %w[alice bobby].map { |name| join(name) }
    expect(players.map(&:first)).to eq([0, 1])

    code, socket = login('carol', 'password')
    expect(code).to eq(7)
    expect { Timeout.timeout(2) { socket.read } }.not_to raise_error
  end

  it 'stops cleanly when asked' do
    Process.kill(:TERM, @pid)
    Timeout.timeout(5) { sleep 0.05 while running? }
    expect(@status.exitstatus).to eq(0)
  end
end
