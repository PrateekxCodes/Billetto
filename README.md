# Billetto Rails Engineer Test - Events & Voting

A Ruby on Rails application that ingests event data from the Billetto API and implements an event-driven voting system using Rails Event Store and Clerk.com authentication.

## Table of Contents
- [Objective](#objective)
- [Architecture & Tech Stack](#architecture--tech-stack)
  - [Core Technologies](#core-technologies)
  - [Design Choices](#design-choices)
- [Setup Guide](#setup-guide)
- [Data Ingestion](#data-ingestion)
- [Running Tests](#running-tests)
- [Rails Event Store Setup](#rails-event-store-setup)

---

## Objective
The goal of this project is to demonstrate:
1. **API Integration**: Fetching and persisting data from the Billetto Public Events API.
2. **Event-Driven Architecture**: Using Rails Event Store (RES) to handle voting logic.
3. **Modern Authentication**: Integrating Clerk.com for secure user management.
4. **Testing**: Comprehensive coverage with RSpec, including model, request, and system (E2E) tests.

---

## Architecture & Tech Stack

### Core Technologies
- **Ruby 4.0.3**
- **Rails 8.1.3**
- **PostgreSQL** (Primary database)
- **Rails Event Store (RES)** (Domain event logging and stream management)
- **Clerk.com** (User authentication)
- **RSpec** (Testing framework)

### Design Choices
- **Command Bus Pattern**: Voting logic is encapsulated in `Voting::Upvote` and `Voting::Downvote` commands. This keeps controllers thin and ensures business logic is validated and executed consistently.
- **Event Sourcing (Lite)**: Instead of just updating a counter in a database, every vote is recorded as an immutable event (`Voting::EventUpvoted`). This provides a perfect audit trail.
- **Read Models (Projections)**: To maintain high performance, we use a `VoteCount` read model. It listens for voting events and updates a standard SQL table for fast retrieval on the listing page.
- **Multi-Streaming**: Events are linked to both `Event$ID` and `User$ID` streams, allowing us to easily check "What has happened to this event?" and "What has this user done?".

---

## Setup Guide

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd billetto
   ```

2. **Install Dependencies**
   ```bash
   bundle install
   ```

3. **Database Setup**
   Ensure PostgreSQL is running, then:
   ```bash
   rails db:prepare
   ```

4. **Environment Configuration**
   Create a `.env` file in the root directory with your keys:
   ```bash
   # Clerk.com Configuration
   CLERK_PUBLISHABLE_KEY=pk_test_...
   CLERK_SECRET_KEY=sk_test_...

   # Billetto API Configuration
   BILLETTO_ACCESS_KEY_ID=...
   BILLETTO_ACCESS_KEY_SECRET=...
   ```

5. **Start the Server**
   ```bash
   bin/dev
   ```

---

## Data Ingestion
To fetch the latest events from the Billetto API and populate your local database:
```bash
rails runner "Billetto::Ingestor.new.ingest"
```
*This task maps API attributes (title, date, image, description) to the local `Event` model and handles basic data validation.*

---

## Running Tests
The project uses RSpec for testing.
```bash
# Run all tests
bundle exec rspec

# Run specific categories
bundle exec rspec spec/models   # Model validations
bundle exec rspec spec/requests # API/Controller specs
bundle exec rspec spec/system   # Browser-based E2E tests
bundle exec rspec spec/domain   # Business logic & Event Store specs
```

---

## Rails Event Store Setup

The project uses Rails Event Store 2.18. Key configuration details:
- **Initializer**: `config/initializers/rails_event_store.rb` sets up the `Client` and the `CommandBus`.
- **Subscriptions**: `lib/application_subscriptions.rb` registers the `VoteCountReadModel` to listen for voting events.
- **Schema**: Standard RES tables (`event_store_events` and `event_store_events_in_streams`) are used for event persistence.
- **Validation**: All events inherit from a base `Fact` class (`app/domain/fact.rb`) which enforces a strict schema for event data.
