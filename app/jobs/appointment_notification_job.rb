class AppointmentNotificationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(appointment_id, event_type)
    raise "temporary error"

    appointment = Appointment.find(appointment_id)

    if event_type == "created"
      Rails.logger.info "Notification: Appointment created for #{appointment.patient_name}"
    elsif event_type == "cancelled"
      Rails.logger.info "Notification: Appointment cancelled for #{appointment.patient_name}"
    end
  end
end
