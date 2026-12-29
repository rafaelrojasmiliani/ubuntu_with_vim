# Repository Guidelines for AI Assistants

## Legacy Support (Do Not Remove)

One of the primary goals of this repository is to maintain working Dockerfiles and install scripts for **legacy Ubuntu and ROS / ROS 2 distributions** (including `kinetic`, `melodic`, `noetic`, `foxy`, `galactic`, `humble`, `jazzy`, and older Ubuntu LTS releases).

- **Do not remove** legacy distribution branches, checks, or compatibility packages from install scripts just because a distro is EOL or not currently listed in `.github/workflows/push.yml`.
- When refactoring scripts, preserve existing support for older distributions unless explicitly asked to drop them.

## Commit Style

- Keep commits small, focused, and conceptually closed (one bug fix or refactor per commit).
