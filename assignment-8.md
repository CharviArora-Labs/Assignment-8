Here is your content properly formatted as **Markdown with `bash` and `ruby` code blocks** so it can go directly into `docs/assignment-08.md`.

````markdown
# Assignment 08 – Background Jobs with Sidekiq

## Objective

Implement asynchronous appointment notifications using **Sidekiq** and **Redis** to ensure that user-facing requests remain fast and reliable.

---

# Implementation Steps

## Step 1 – Configure Redis and Sidekiq

Redis acts as the **message broker** for Sidekiq. Jobs are pushed to Redis and processed by Sidekiq workers.

### Verification

```bash
redis-cli ping
````

Expected output:

```bash
PONG
```

---

## Step 2 – Create Notification Job

Generate a job:

```bash
rails generate job AppointmentNotification
```

### Job Implementation

```ruby
class AppointmentNotificationJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: 5.seconds, attempts: 3

  def perform(appointment_id, event_type)
    appointment = Appointment.find(appointment_id)

    if event_type == "created"
      Rails.logger.info "Notification: Appointment created for #{appointment.patient_name}"
    elsif event_type == "cancelled"
      Rails.logger.info "Notification: Appointment cancelled for #{appointment.patient_name}"
    end
  end
end
```

### Key Concepts

* `queue_as :default` assigns the job to the default queue
* `retry_on` allows safe retry of failed jobs

---

## Step 3 – Trigger Job from Service Layer

When an appointment is created or cancelled, enqueue the job:

```ruby
AppointmentNotificationJob.perform_later(appointment.id, "created")
```

Using `perform_later` ensures the job runs **asynchronously**.

---

## Step 4 – Validate Job Execution

Run Sidekiq:

```bash
bundle exec sidekiq
```

Create an appointment using an API request or Rails console.

### Example Console Test

```ruby
AppointmentNotificationJob.perform_later(Appointment.first.id, "created")
```

Sidekiq logs should show:

```bash
INFO: start
AppointmentNotificationJob
Notification: Appointment created for Alice
INFO: done
```

This confirms that the job executed successfully.

---

# Evidence of Queue Execution

Evidence can be shown via:

* Sidekiq terminal logs
* Rails `development.log`

### Example Log Snippet

```bash
2026-03-06T07:30:12Z pid=12345 INFO: start
Notification: Appointment created for Alice
INFO: done
```

---

# Retry Behaviour

If an exception occurs during job execution, Sidekiq retries automatically.

### Configured Retry Policy

* Attempts: **3**
* Delay: **5 seconds**

### Example Failure Flow

1. Job fails due to exception
2. Sidekiq logs failure
3. Job re-enters queue
4. Worker retries until attempts are exhausted

This ensures temporary failures do not permanently break workflows.

---

# Self-Check Questions

## 1. Why should notifications be asynchronous?

Notifications often involve external systems (email, SMS, APIs). Running them synchronously increases response time and reduces reliability. Background jobs keep user requests fast and resilient.

---

## 2. How does retry avoid duplicate effects?

Retry-safe jobs use identifiers (such as **appointment IDs**) rather than performing irreversible actions repeatedly. The job logic should be **idempotent**, so multiple runs produce the same result.

---

## 3. What proves job execution?

Evidence includes:

* Sidekiq worker logs
* Rails development logs
* Visible job processing output in the Sidekiq terminal

These confirm that the background worker pulled the job from Redis and executed it.

