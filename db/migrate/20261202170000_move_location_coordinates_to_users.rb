class MoveLocationCoordinatesToUsers < ActiveRecord::Migration
  def up
    add_column :users, :lat, :decimal, :precision => 15, :scale => 10
    add_column :users, :lng, :decimal, :precision => 15, :scale => 10

    execute <<-SQL
      UPDATE users
      INNER JOIN profiles ON profiles.user_id = users.id
      SET users.lat = profiles.lat, users.lng = profiles.lng
    SQL

    remove_column :profiles, :lat
    remove_column :profiles, :lng
  end

  def down
    add_column :profiles, :lat, :decimal, :precision => 15, :scale => 10
    add_column :profiles, :lng, :decimal, :precision => 15, :scale => 10

    execute <<-SQL
      UPDATE profiles
      INNER JOIN users ON users.id = profiles.user_id
      SET profiles.lat = users.lat, profiles.lng = users.lng
    SQL

    remove_column :users, :lat
    remove_column :users, :lng
  end
end
