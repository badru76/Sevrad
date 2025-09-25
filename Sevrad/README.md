 Sevra - Digital Garden Preservation System
A secure time-lock contract for STX tokens with botanical stewardship on the Stacks blockchain

Sevra transforms the concept of cryptocurrency storage into a living, breathing digital garden where your STX tokens grow over time through a sophisticated time-lock mechanism with built-in safety features.

🌟 Overview
Sevra is a Clarity smart contract that implements a botanical-themed time-lock system for STX tokens. Users become "gardeners" who plant digital gardens, sow STX seeds, and harvest them after a predetermined germination period. The system includes a stewardship mechanism for emergency recovery and flexible time management.

✨ Key Features
🌿 Garden Lifecycle
Plant Gardens: Create a time-locked vault with customizable germination periods
Sow Seeds: Deposit STX tokens that grow over time
Harvest Seeds: Withdraw your STX after the germination period completes
Water Gardens: Maintain activity and reset drought timers
🛡️ Security & Recovery
Steward System: Assign trusted guardians for emergency recovery
Drought Protection: Automatic failsafes for inactive accounts
Flexible Time Controls: Extend germination periods as needed
⏰ Time Management
Minimum germination: 1 day (144 blocks)
Maximum germination: 1 year (52,560 blocks)
Default harvest season: 30 days (4,320 blocks)
Customizable harvest windows
🚀 Getting Started
Prerequisites
Stacks wallet (Hiro Wallet, Xverse, etc.)
STX tokens for depositing
Basic understanding of Stacks blockchain
Installation
Deploy the sevra.clar contract to your Stacks environment
Verify the contract deployment
Start planting your digital garden!
📖 Usage Guide
Creating Your Garden
;; Plant a garden with 30-day germination and optional steward
(contract-call? .sevra plant-garden u4320 (some 'SP123...STEWARD) u4320)
Depositing STX (Sowing Seeds)
;; Deposit 1000 microSTX into your garden
(contract-call? .sevra sow-seeds u1000)
Checking Garden Status
;; View your garden's current state
(contract-call? .sevra get-garden-status tx-sender)

;; Check if your garden has bloomed (ready for harvest)
(contract-call? .sevra has-bloomed tx-sender)

;; See remaining time until harvest
(contract-call? .sevra get-remaining-growth-time tx-sender)
Harvesting Your STX
;; Harvest 500 microSTX (only after germination period)
(contract-call? .sevra harvest-seeds u500)
Garden Maintenance
;; Water your garden to reset drought timer
(contract-call? .sevra water-garden)

;; Extend germination period by 7 days
(contract-call? .sevra extend-germination u1008)

;; Assign or change steward
(contract-call? .sevra assign-steward (some 'SP456...NEW-STEWARD))
🏗️ Contract Architecture
Core Data Structures
Garden Map (seed-banks)

seeds: Amount of STX deposited (in microSTX)
bloom-height: Block height when harvest becomes available
germination-cycle: Duration of the lock period
steward: Optional trusted guardian principal
steward-status: Certification level of the steward
harvest-season: Window for harvesting after bloom
last-watering: Last activity timestamp
seed-variety: Type of token (currently "STX")
Function Categories
Garden Management

plant-garden: Initialize a new garden
sow-seeds: Deposit STX tokens
harvest-seeds: Withdraw available STX
water-garden: Refresh activity timer
Time Controls

extend-germination: Increase lock duration
get-remaining-growth-time: Check time until harvest
Stewardship

assign-steward: Set emergency guardian
rescue-harvest: Emergency recovery by steward
Status Queries

get-garden-status: View complete garden state
has-bloomed: Check if harvest is ready
can-perform-rescue-harvest: Verify steward rescue conditions
🛠️ Advanced Features
Steward System
The stewardship system provides emergency recovery mechanisms:

Steward Types

STEWARD-CERTIFIED (1): Full rescue privileges
STEWARD-APPRENTICE (2): Limited functionality (future use)
STEWARD-RETIRED (0): No privileges
Rescue Conditions A certified steward can perform rescue harvest when:

Harvest season has expired, OR
Garden has been inactive (drought period >= harvest season)
Drought Protection
Gardens track their last watering time. If a garden becomes inactive for longer than its harvest season, the assigned steward can perform an emergency harvest to prevent permanent loss of funds.

Time Flexibility
Gardeners can extend their germination periods at any time (within limits), allowing for flexible savings strategies and changing market conditions.

🔒 Security Features
Access Controls
Only garden owners can sow seeds and harvest their own gardens
Only assigned stewards can perform rescue harvests
Head gardener role reserved for contract administration
Validation Safeguards
Germination cycles must be within valid ranges (1 day - 1 year)
Harvest amounts cannot exceed deposited seeds
Extension periods must meet minimum requirements
Steward assignments validated for security
Emergency Mechanisms
Steward rescue system for abandoned gardens
Drought detection and recovery
Time-based safety nets
📋 Error Codes
Code	Constant	Description
100	ERR-ACCESS-FORBIDDEN	Unauthorized access attempt
101	ERR-NO-GARDEN	Garden doesn't exist
102	ERR-GARDEN-EXISTS	Garden already exists
103	ERR-STILL-GROWING	Germination period not complete
104	ERR-HARVEST-FINISHED	Harvest window expired
105	ERR-INSUFFICIENT-SEEDS	Not enough STX in garden
106	ERR-INVALID-GERMINATION-CYCLE	Invalid time period
107	ERR-EXTENSION-TOO-BRIEF	Extension too short
108	ERR-INVALID-STEWARD	Steward validation failed
109	ERR-NO-STEWARD	No steward assigned
110	ERR-STEWARD-NOT-CERTIFIED	Steward lacks privileges
🎯 Use Cases
Personal Savings
Long-term STX hodling with time-lock discipline
Goal-based savings with flexible timelines
Emergency access through trusted stewards
Family Finance
Parent-managed accounts for children
Inheritance planning with steward succession
Collaborative savings goals
DeFi Integration
Time-locked liquidity provision
Staking with withdrawal restrictions
DAO treasury management
Business Applications
Employee compensation vesting
Escrow services with time delays
Automated savings programs
🧪 Testing
Local Testing
# Install Clarinet
npm install -g @hirosystems/clarinet-cli

# Run tests
clarinet test

# Deploy locally
clarinet deploy --testnet
Test Scenarios
Garden creation and management
Time-based restrictions
Steward rescue functionality
Error handling and edge cases
Multi-user interactions
🤝 Contributing
We welcome contributions to Sevra! Please:

Fork the repository
Create feature branches
Add comprehensive tests
Submit pull requests with clear descriptions
Development Guidelines
Follow Clarity best practices
Maintain botanical naming conventions
Ensure backward compatibility
Document all public functions
Include error handling
