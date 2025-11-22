# RewardForge

A Bitcoin-native incentive and loyalty engine built on Stacks blockchain.

## Overview

RewardForge is a decentralized incentive system for managing participant profiles, tracking campaign completions, and distributing prizes on-chain. The platform enables transparent reward programs and immutable loyalty records backed by Bitcoin's security.

## Features

- **Participant Enrollment**: Register new users with initial loyalty tiers
- **Campaign Management**: Rewards managers can create campaigns with prize amounts and engagement requirements
- **Completion Tracking**: Participants can enter and complete campaigns with verified records on-chain
- **Prize Distribution**: Automatic allocation of prizes upon campaign completion
- **Loyalty System**: Dynamic tier progression based on accumulated engagement scores
- **Transparent Analytics**: Read-only functions for querying participant profiles, campaign details, and platform statistics

## Contract Functions

### Public Functions

#### `join-program`
Initializes a new participant profile with default values.

**Returns:** `(ok true)` or error code

#### `create-campaign (description, prize-amount, engagement-requirement)`
Creates a new campaign (rewards manager only).

**Parameters:**
- `description`: Campaign description (max 50 characters)
- `prize-amount`: Prize value for completion
- `engagement-requirement`: Participation difficulty metric

**Returns:** New campaign ID or error code

#### `enter-campaign (campaign-id)`
Starts completion tracking for a specific campaign.

**Parameters:**
- `campaign-id`: ID of the campaign to enter

**Returns:** `(ok true)` or error code

#### `complete-campaign (campaign-id, participation-score)`
Completes a campaign and distributes prize.

**Parameters:**
- `campaign-id`: ID of the completed campaign
- `participation-score`: Participation quality metric

**Returns:** `{ prize, new-tier }` or error code

#### `redeem-prizes`
Claims all accumulated prizes from completed campaigns.

**Returns:** `{ redeemed-prizes, remaining-prizes }` or error code

### Read-Only Functions

#### `get-participant-profile (participant)`
Retrieves complete profile data for a participant.

#### `get-campaign-details (campaign-id)`
Returns details about a specific campaign.

#### `get-participant-campaign-history (participant, campaign-id)`
Fetches completion and prize status for a participant's campaign.

#### `get-total-prizes-distributed`
Returns total prizes distributed across the platform.

## Data Structures

### Participant Profile
```clarity
{
  loyalty-tier: uint,
  engagement-score: uint,
  prizes-won: uint,
  campaigns-completed: uint,
  last-activity: uint
}
```

### Campaign
```clarity
{
  description: (string-ascii 50),
  prize-amount: uint,
  engagement-requirement: uint,
  is-active: bool
}
```

### Campaign History
```clarity
{
  completion-status: uint,
  prize-awarded: bool,
  claim-block: uint
}
```

## Error Codes

- `u401` - Access denied (not rewards manager)
- `u402` - Insufficient engagement
- `u403` - Invalid campaign ID
- `u404` - Prize already claimed
- `u405` - Campaign inactive/closed
- `u406` - Participant already joined
- `u407` - Participant not joined
- `u408` - Campaign not entered

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy rewardforge
```

## Testing

Run the test suite:

```bash
clarinet test
```

## Use Cases

- **Retail Loyalty Programs**: Blockchain-based customer rewards and points
- **Marketing Campaigns**: Verifiable promotional campaign participation
- **Referral Programs**: Transparent referral tracking and reward distribution
- **Affiliate Networks**: Automated commission distribution for affiliates
- **Contest Management**: Fair and transparent competition prize allocation
- **Customer Engagement**: Gamified interaction programs with verifiable rewards

## Benefits

- **Immutable Records**: All campaign completions permanently secured by Bitcoin
- **Transparent Distribution**: Complete audit trail of prize allocation
- **Verifiable Participation**: On-chain proof of campaign completion
- **Portable Loyalty**: Participants own their tier status and history
- **Decentralized**: No central authority manipulating reward systems

## Prize Economics

The platform uses a flexible prize allocation system where:
- Each campaign has a customizable prize amount
- Participants accumulate prizes across multiple campaigns
- Prize values can represent monetary rewards, points, or NFTs
- Loyalty tiers provide progressive benefits and recognition
- Managers adjust requirements based on campaign objectives

## Integration Examples

### Web3 Frontend
```javascript
// Join the rewards program
await contractCall({
  contractAddress: 'SP...',
  contractName: 'rewardforge',
  functionName: 'join-program',
  functionArgs: []
});

// Enter a campaign
await contractCall({
  contractAddress: 'SP...',
  contractName: 'rewardforge',
  functionName: 'enter-campaign',
  functionArgs: [uintCV(campaignId)]
});

// Complete a campaign
await contractCall({
  contractAddress: 'SP...',
  contractName: 'rewardforge',
  functionName: 'complete-campaign',
  functionArgs: [uintCV(campaignId), uintCV(participationScore)]
});

// Redeem prizes
await contractCall({
  contractAddress: 'SP...',
  contractName: 'rewardforge',
  functionName: 'redeem-prizes',
  functionArgs: []
});
```

## Loyalty Tier Benefits

Create tiered reward structures with:
- Bronze, Silver, Gold, Platinum tiers
- Exclusive campaign access per tier
- Multiplier bonuses for higher tiers
- Special recognition and perks
- VIP experiences for top tiers

## Campaign Types

Support diverse campaign formats:
- Purchase-based rewards
- Social media engagement
- Referral milestones
- Product reviews
- Survey completions
- Community contributions

## Analytics Dashboard

Track key performance indicators:
- Participant acquisition rates
- Campaign completion metrics
- Prize redemption patterns
- Loyalty tier distributions
- Engagement score trends
- ROI per campaign

## Governance

The manager role can be transitioned to decentralized control:
- Community voting on campaigns
- Multi-sig manager committees
- DAO-based prize allocation
- Democratic program governance
- Transparent decision-making

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
