Srvivr::Application.configure do
  # Settings specified here will take precedence over those in config/application.rb

  # Cache application classes and templates for faster Docker development requests.
  # Restart the web service after changing application code or views.
  config.cache_classes = true

  # Log error messages when you accidentally call methods on nil.
  config.whiny_nils = true

  # Show full error reports and disable caching
  config.consider_all_requests_local       = true
  config.action_controller.perform_caching = false

  # Don't care if the mailer can't send
  config.action_mailer.raise_delivery_errors = false

  # Print deprecation notices to the Rails logger
  config.active_support.deprecation = :log

  # Only use best-standards-support built into browsers
  config.action_dispatch.best_standards_support = :builtin

  # Do not compress assets
  config.assets.compress = false

  # Bundle manifest assets to reduce development request overhead.
  config.assets.debug = false
end
