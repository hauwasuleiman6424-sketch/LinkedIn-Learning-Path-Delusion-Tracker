## Overview

This PR introduces two smart contracts that create a blockchain-based accountability system for online learning. The system tracks the relationship between course certifications and actual skill implementation, while monitoring learning behavior patterns to detect mindless content consumption.

## Contracts Implemented

### 1. certificate-screenshot-to-skill-ratio.clar (321 lines)

A comprehensive contract that manages the lifecycle of course certifications and their validation through real project implementations.

**Key Features:**
- Certificate registration with metadata and confidence levels
- Project submission linked to certificates
- Peer review system with ratings and comments
- Skill ratio calculation (projects per certificate)
- Owner verification system
- Certificate deactivation functionality

**Core Functions:**
- `register-certificate`: Register course completion with metadata
- `submit-project`: Link project implementations to certificates
- `submit-review`: Enable peer reviews with ratings (1-5 scale)
- `verify-project`: Admin verification of submitted projects
- `calculate-skill-ratio`: Calculate meaningful metrics

**Data Structures:**
- Certificate records with completion dates and confidence levels
- Project implementations with repository links
- Review system with rating and comment support
- Index mappings for efficient lookups

### 2. autoplay-next-video-trap-counter.clar (386 lines)

A behavioral tracking contract that monitors video learning sessions to promote mindful learning practices.

**Key Features:**
- Learning session management with start/end tracking
- Playback speed monitoring (0.5x to 3.0x)
- Consecutive session counting
- Retention checkpoint system
- Autoplay trap detection algorithm
- User statistics and analytics

**Core Functions:**
- `start-session`: Begin tracking a learning session
- `end-session`: Complete session with duration tracking
- `record-checkpoint`: Mark retention checkpoints
- `break-consecutive-chain`: Manual intervention to reset patterns
- `calculate-trap-score`: Algorithm to detect problematic patterns
- `is-in-autoplay-trap`: Boolean check for trap conditions

**Data Structures:**
- Session records with playback speed and duration
- Checkpoint system for retention tracking
- User statistics aggregation
- Active session tracking per user

## Technical Implementation

**Standards & Best Practices:**
- Pure Clarity implementation without cross-contract calls
- Comprehensive error handling with descriptive error codes
- Type-safe data structures using Clarity's type system
- Read-only functions for efficient data queries
- Proper access control with owner-only functions

**Validation:**
- All contracts pass `clarinet check` validation
- Input validation for all user-provided data
- Range checks for numeric inputs (confidence levels, ratings, speeds)
- Authorization checks to prevent unauthorized access

**Data Integrity:**
- Nonce-based ID generation for uniqueness
- Index tracking for efficient iteration
- Counter maps for quick lookups
- Default value handling for optional data

## Testing

Both contracts include generated test files:
- `tests/certificate-screenshot-to-skill-ratio.test.ts`
- `tests/autoplay-next-video-trap-counter.test.ts`

## Configuration

Updated `Clarinet.toml` with both contract definitions and proper path configurations.

## Use Cases

**Certificate Contract:**
1. Learner completes online course → registers certificate
2. Learner builds project using skills → submits implementation
3. Peers review project → submit ratings and comments
4. System calculates skill-to-certificate ratio for transparency

**Autoplay Counter Contract:**
1. User starts learning session → tracks metadata
2. System monitors playback speed and duration
3. User marks retention checkpoints during learning
4. System detects patterns indicating mindless consumption
5. Provides awareness reports to promote better habits

## Impact

This system creates transparent, immutable records that:
- Promote accountability in online learning
- Encourage skill application over certificate collection
- Detect and raise awareness of ineffective learning patterns
- Enable data-driven insights into learning behaviors
- Foster a culture of mindful, effective learning

## Co-Authorship

Co-Authored-By: Warp <agent@warp.dev>
