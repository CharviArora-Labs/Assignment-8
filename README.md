````markdown
# Background Jobs with Sidekiq – Appointment App

This project demonstrates how to use **Sidekiq** and **Redis** with a Rails application to process background jobs asynchronously. The goal is to keep HTTP requests fast while handling notification logic outside the main request cycle.

---

# Tech Stack

- Ruby on Rails  
- Sidekiq  
- Redis  
- ActiveJob  

---

# Why Background Jobs?

In production systems, tasks like sending notifications, emails, or calling external APIs should not block the user request.

Background jobs allow us to:

- Keep request latency low  
- Retry failures safely  
- Isolate external or slow work  

In this project, appointment notifications are processed asynchronously using **Sidekiq**.

---

# Setup Instructions

## 1. Install Dependencies

Ensure Redis is installed and running.

```bash
brew install redis
brew services start redis
````

Install project gems:

```bash
bundle install
```

---

## 2. Configure Sidekiq

Add the gem to the **Gemfile**:

```ruby
gem 'sidekiq'
```

Run:

```bash
bundle install
```

---

## 3. Configure ActiveJob Adapter

Update `config/application.rb`:

```ruby
config.active_job.queue_adapter = :sidekiq
```

---

## 4. Start Services

Start the Rails server:

```bash
rails server
```

Start Sidekiq in another terminal:

```bash
bundle exec sidekiq
```

You should see logs indicating Sidekiq has connected to Redis and started processing jobs.

---

# How the Flow Works

1. User creates an appointment
2. Controller saves the appointment
3. A background job is enqueued
4. Sidekiq pulls the job from Redis
5. Notification logic runs asynchronously

This ensures the user request returns quickly while work continues in the background.

---

# Example Job Execution Log

```
INFO: start
AppointmentNotificationJob
Notification: Appointment created for Alice
INFO: done
```

This confirms that Sidekiq successfully processed the background job.

```
