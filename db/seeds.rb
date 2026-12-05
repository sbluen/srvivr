unless Rails.env.development?
  raise "The bundled seed data is only for the development environment."
end

module DevelopmentSeedData
  def self.import_locations(connection)
    path = File.join(Rails.root, 'db', 'locations_seed.sql')
    imported = 0
    File.foreach(path) do |line|
      next unless line.start_with?('INSERT INTO `locations` VALUES ')

      connection.execute(line)
      imported += 1
    end
    raise "No location INSERT statements found in #{path}." if imported == 0
  end

  def self.import_tsv(connection, path, table, columns)
    column_sql = columns.map { |column| "`#{column}`" }.join(', ')
    values = []
    imported = 0

    File.foreach(path) do |line|
      fields = line.chomp.split("\t", -1)
      unless fields.length == columns.length
        raise "Invalid seed row in #{path}: expected #{columns.length} columns, got #{fields.length}."
      end

      values << "(#{fields.map { |field| connection.quote(field) }.join(', ')})"
      imported += 1
      if values.length == 200
        connection.execute("INSERT INTO `#{table}` (#{column_sql}) VALUES #{values.join(', ')}")
        values = []
      end
    end

    unless values.empty?
      connection.execute("INSERT INTO `#{table}` (#{column_sql}) VALUES #{values.join(', ')}")
    end
    raise "No seed rows found in #{path}." if imported == 0
  end
end

connection = ActiveRecord::Base.connection
ActiveRecord::Base.transaction do
  if Location.count == 0
    puts 'Importing development locations...'
    DevelopmentSeedData.import_locations(connection)
  end

  if User.count == 0
    python_script = File.join(Rails.root, 'db', 'pythonseeds.py')
    python = ENV['PYTHON'] || 'python'
    unless system(python, python_script)
      raise "Failed to run #{python_script} with #{python}."
    end

    DevelopmentSeedData.import_tsv(
      connection,
      '/tmp/userdata.txt',
      'users',
      ['id', 'name', 'password_digest', 'created_at', 'updated_at', 'usertype', 'lat', 'lng']
    )
    DevelopmentSeedData.import_tsv(
      connection,
      '/tmp/profiledata.txt',
      'profiles',
      ['id', 'user_id', 'age', 'image_url', 'description', 'created_at', 'updated_at',
       'gender', 'username']
    )
    DevelopmentSeedData.import_tsv(
      connection,
      '/tmp/frienddata.txt',
      'friends',
      ['id', 'inviter_id', 'invitee_id', 'confirmed', 'created_at', 'updated_at',
       'small_id', 'big_id']
    )
  end
end
