# Rails 3.1's static middleware uses this accessor even when page caching is disabled.
unless ActionController::Base.respond_to?(:page_cache_extension)
  class << ActionController::Base
    attr_accessor :page_cache_extension
  end
  ActionController::Base.page_cache_extension = '.html'
end
