require "rails/all"

module AppointmentApp
  class Application < Rails::Application
    config.load_defaults 8.1

    # THIS MUST EXIST
    config.active_job.queue_adapter = :sidekiq
  end
end
