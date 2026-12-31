# Pi Agent System

This directory contains the configuration and core logic for Pi's agent system.

## Architecture
- **Agents**: Multi-turn, stateful entities (e.g., Coordinator, Implementer) that manage high-level tasks and maintain their own context.
- **Skills**: Stateless, context-sharing tools and instructions used for specific, narrow-scope actions.
- **Dispatcher**: The central routing logic that decides whether a request should be handled by a specific agent or as a standard pass-through.

## Core Components
- `pi/core/`: Contains the `Agent` class, the `Loader` for discovering definitions, and the `Dispatcher` for routing.
- `pi/agents/`: Contains the Markdown definitions for the project's primary agents.
- `pi/plugins/`: Contains third-party or modular agent plugins.

## Official Documentation
For the official Pi SDK, agent specifications, and skill definitions, refer to the internal Pi documentation located at:
`~/.pi/agent/install/releases/1.10.0/node_modules/@earendil-works/pi-coding-agent/docs`
