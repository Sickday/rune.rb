module Rune::Database::Providers
  PostgreSQL = Dry::Container::Namespace.new('database') do

    # Load from environment variables
    Dotenv.load

    begin
      require 'pg'
    rescue LoadError
      puts "The `pg` gem is not installed. Please install the `pg` gem, then retry this command."
      exit
    end

    # Create connection
    connection = Sequel.postgres(
      ENV['RRB_DB_NAME'],
      host: ENV['RRB_DB_HOST'],
      port: ENV['RRB_DB_PORT'],
      user: ENV['RRB_DB_USERNAME'],
      password: ENV['RRB_DB_PASSWORD'])

    # Setup extensions
    connection.extension(:pg_array, :pg_json, :pg_inet)

    # Setup Sequel extension
    Sequel.extension(:pg_array_ops, :pg_json_ops, :pg_inet_ops)

    # Register connection
    register('connection', connection)
  rescue StandardError => e
    puts "An error occurred while connecting to the database: #{e.message}", e.backtrace&.join("\n")
  end
end

