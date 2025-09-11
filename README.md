# Ryntex

![License](https://img.shields.io/badge/License-MIT-green.svg)

Ryntex delivers a streamlined Kanban solution tailored for freelancers and small teams looking for effective task management without unnecessary overhead. Core modules include Boards, Lists, and Cards, all with robust drag-and-drop via Turbo/Stimulus and `acts_as_list`. Modular AI features assist in prioritization and suggestions, while integrations allow direct import from GitHub and PDF invoice generation upon task completion. Defaults support rapid setup, and comprehensive development fallbacks ensure reliability.

## Table of Contents
- [Features](#features)
- [Requirements](#requirements)
- [Project Overview](#project-overview)
- [Quick Start](#quick-start)
- [API Keys](#api-keys)
- [Usage](#usage)
- [Deployment](#deployment)
- [Contributing](#contributing)
- [License](#license)
- [Screenshots](#screenshots)
- [References](#references)

## Features
- Kanban components: Boards, Lists, Cards.
- Modern drag-and-drop implementation (Turbo/Stimulus, `acts_as_list`).
- AI-assisted task prioritization and analysis (OpenAI API, fallback mechanisms for dev environments).
- Automated suggestions for workflow enhancement and deadline management.
- GitHub issues import with label-to-priority reconciliation.
- PDF invoice generation from completed cards.
- Security-first design with Lockbox stubs in place for future encryption.
- Progressive Web App features (installable, supports offline access).

## Requirements
- Ruby 3.4+
- Rails 8
- PostgreSQL 13 or newer
- Node.js 18+ and Yarn

## Project Overview

**What:**  
A minimal Kanban board application leveraging pragmatic AI for workflow optimization.

**Why:**  
Organize project workflows, delegate prioritization, and automate recommendations with minimal configuration.

**How:**  
Built using Rails 8, Turbo, and Stimulus. Integrates OpenAI for AI-driven features and provides services for GitHub imports and invoicing.

## Quick Start

### 1) Clone the repository
```bash
git clone https://github.com/Abwaze19/Ryntex.git
cd Ryntex
```

### 2) Install dependencies
```bash
bin/setup
# Or individually:
bundle install
yarn install --frozen-lockfile || yarn install
```

### 3) Initialize the database
```bash
bin/rails db:create db:migrate db:seed
```
Seed data includes a demo account and reference tasks.

### 4) Start the application
- **Local**
  ```bash
  bin/dev
  # or
  bin/rails s
  ```
- **Docker**
  ```bash
  docker compose up --build
  ```
Access via [http://localhost:3000](http://localhost:3000).

## API Keys

AI features employ fallback mechanisms in development mode. Review `API_KEY_SETUP.md` for details.

- `OPENAI_API_KEY`  
  - Optional for development. Required in production.  
  - Set as ENV, configured in `config/initializers/openai.rb`.
- `GITHUB_TOKEN`  
  - Optional.  
  - Configurable per-user via the in-app Settings page.

Sample environment setup:
```bash
export OPENAI_API_KEY=sk-...
# GitHub token configurable in-app or via environment for integration flows
```

## Usage

- Authenticate using demo credentials from `db/seeds.rb` or by registering.
- Create Boards, Lists (To Do / Doing / Done), and populate with Cards.
- Access AI tools:
  - Run prioritization via dedicated board actions or jobs.
  - Get suggestions and due dates on individual card views.
- GitHub integration:
  - Save user token in Settings, import repository issues directly to boards.
- Invoicing:
  - Mark Cards as complete and trigger PDF invoice generation for the selected board.

*Docker deployment note*: First-time setup may require running DB commands inside the container:  
```bash
docker compose run --rm web bin/rails db:setup
```

## Deployment

- To build a Docker image:
```bash
docker build -t ryntex .
```
- For platforms like Render or Heroku:
    - Set `RAILS_MASTER_KEY`, `DATABASE_URL`, `OPENAI_API_KEY`.
    - Execute `rails db:migrate`.
    - Scale background workers as required for job processing.

## Contributing

- Submit small, targeted pull requests.
- Conform to existing code standards (Rubocop/Rails best practices).
- Use clear nomenclature and modular service objects.
- Place new/updated tests in the `test/` directory.

## License

[MIT](LICENSE)

## Screenshots

Current screenshots (update as needed):

### Sign In
![Sign In](docs/screenshots/users-sign-in.png "Sign In")

### Sign Up
![Sign Up](docs/screenshots/users-sign-up.png "Sign Up")

### Boards
![Boards](docs/screenshots/boards.png "Boards")

### Dashboard
![Dashboard](docs/screenshots/dashboard.png "Dashboard")

### Invoice
![Invoice](docs/screenshots/invoice.png "Invoice PDF")

## References

- Documentation structure adapted from Jumpstart Rails and micro-trello templates.
- AI integration methodologies referenced from community OpenAI Rails projects.
- Repository: [https://github.com/Abwaze19/Ryntex.git](https://github.com/Abwaze19/Ryntex.git)