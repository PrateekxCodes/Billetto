# Billetto Rails Engineer Test

## Setup Instructions

1. **Prerequisites**: Ruby 4.0.3, Rails 8.1.3, PostgreSQL.
2. **Installation**:
   ```bash
   bundle install
   rails db:create db:migrate
   ```
3. **Environment Variables**:
   Create a `.env` file or set the following:
   - `CLERK_SECRET_KEY`: Your Clerk Secret Key.
   - `CLERK_PUBLISHABLE_KEY`: Your Clerk Publishable Key.
   - `BILLETTO_ACCESS_KEY_ID`: Your Billetto API key ID.
   - `BILLETTO_ACCESS_KEY_SECRET`: Your Billetto API key secret.
4. **Data Ingestion**:
   To fetch events from Billetto:
   ```bash
   rails runner "Billetto::Ingestor.new.ingest"
   ```
5. **Running Tests**:
   ```bash
   bundle exec rspec
   ```

## Design Choices & Assumptions

### Architecture
- **Event-Driven Voting**: Votes are treated as domain events (`EventUpvoted`, `EventDownvoted`) in Rails Event Store. This ensures a perfect audit trail and allows for easy expansion (e.g., adding user reputation or fraud detection later).
- **Read Model**: A `VoteCount` table acts as a projection of the voting events. This allows for extremely fast reads on the event listing page without querying the event store every time.
- **Command Bus**: All voting logic is encapsulated in self-executing commands (`Voting::Upvote`, `Voting::Downvote`) and dispatched through the application command bus, keeping controllers thin and preserving the domain command boundary.
- **API Ingestion**: Decoupled into `Billetto::Client` (network) and `Billetto::Ingestor` (persistence).

### Assumptions
- **User IDs**: I assume Clerk User IDs are strings and used them as the identifier in the Event Store.
- **Billetto API**: I assumed the list-public-events endpoint follows the structure in the documentation. I implemented a basic mapping for title, date, image, and description.
- **Authentication**: Voting is restricted to logged-in users. The UI disables buttons for guests, and the controller enforces it.

### Notes
- Clerk sign-in/sign-up/sign-out are mounted with Clerk.js. Vote forms attach the active Clerk session token to POST requests so Rails can authenticate the request server-side through `clerk-sdk-ruby`.
- Ingestion is currently a manual runner task, but would typically be a cron job or background worker.
