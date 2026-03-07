class AppointmentsController < ApplicationController
  skip_before_action :verify_authenticity_token

  def create
    appointment = Appointment.create!(
      patient_name: params[:patient_name],
      scheduled_at: params[:scheduled_at],
      status: "scheduled"
    )

    # <-- this must be here
    AppointmentNotificationJob.perform_later(appointment.id, "created")

    render json: appointment
  end

  def cancel
    appointment = Appointment.find(params[:id])
    appointment.update!(status: "cancelled")

    AppointmentNotificationJob.perform_later(appointment.id, "cancelled")

    render json: appointment
  end
end