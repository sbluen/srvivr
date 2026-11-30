require 'active_record/connection_adapters/abstract/schema_definitions'

# Rails 3.1 declares MySQL primary keys nullable, which current MySQL rejects.
module ActiveRecord
  module ConnectionAdapters
    class TableDefinition
      def primary_key(name)
        if @base.adapter_name.downcase == 'mysql2'
          column(name, 'int(11) NOT NULL auto_increment PRIMARY KEY')
        else
          column(name, :primary_key)
        end
      end
    end
  end
end
