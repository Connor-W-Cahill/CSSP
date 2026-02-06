# CSSP — Cyber Security Skills Platform

A Rails-based web application for managing virtual cybersecurity lab environments on AWS. Built for university-level cybersecurity courses to provision, manage, and assign EC2 instances to students.

## Features

- **Instance Management** — Create, start, stop, and terminate AWS EC2 instances
- **User Management** — Google OAuth authentication with admin/student roles via Devise
- **Group System** — Organize students into groups with shared instance access
- **AMI Management** — Inject and manage custom Amazon Machine Images for lab environments
- **Blue Team Mode** — Dedicated interface for defensive security exercises
- **Secrets Management** — Distribute credentials and sensitive data to students securely
- **VPC Controls** — Manage virtual private clouds and security groups

## Tech Stack

- **Backend**: Ruby on Rails 4, SQLite3
- **Auth**: Devise + OmniAuth (Google OAuth2)
- **Cloud**: AWS SDK (EC2 instance management)
- **Frontend**: Bootstrap, ERB templates
- **Deployment**: Docker (dev + prod containers), Puma web server

## Project Structure

```
docker/           # Dev and prod Docker configurations
railsapp/cssp/    # Main Rails application
  app/            # Controllers, models, views, helpers
  config/         # Routes, database, Devise, environment configs
  db/migrate/     # Database migrations
  spec/           # RSpec tests
  scripts/        # Setup and deployment scripts
```

## Setup

```bash
cd docker/cssp-dev
cp secretsTemplate.env secrets.env  # Add your AWS + Google OAuth keys
./build-container.sh
./run-cssp-dev.sh
```
