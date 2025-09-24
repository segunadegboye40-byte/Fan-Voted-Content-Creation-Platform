# 🎬 Fan-Voted Content Creation Platform

> 🚀 Empowering creators through community-driven funding and bias-free content selection

## 📖 Overview

The Fan-Voted Content Creation Platform is a decentralized smart contract that enables creators to propose video and podcast content, receive community funding through token staking, and mint content tokens based on fan votes. This platform eliminates traditional gatekeepers and creates a direct connection between creators and their communities.

## ✨ Key Features

- 🎯 **Proposal Creation**: Creators submit content ideas with funding requirements
- 💰 **Token Staking**: Community members stake STX tokens to support proposals  
- 🗳️ **Community Voting**: Fans vote on proposals using weighted token votes
- 🏆 **Automatic Execution**: Top-voted proposals automatically receive funding
- 🎨 **Content Minting**: Successful creators mint NFT tokens for their content
- 🔒 **Stake Recovery**: Users can withdraw stakes after voting periods end

## 🛠️ Contract Functions

### Core Operations

#### `create-proposal`
Create a new content proposal
```clarity
(create-proposal "My Video Title" "Description of content" "video" u5000000)
```

#### `vote-on-proposal` 
Vote on a proposal with token weight
```clarity
(vote-on-proposal u1 u1000000)
```

#### `stake-on-proposal`
Add additional stake to support a proposal
```clarity
(stake-on-proposal u1 u500000)
```

#### `execute-proposal`
Execute a successful proposal and release funding
```clarity
(execute-proposal u1)
```

#### `mint-content-token`
Mint an NFT token for completed content
```clarity
(mint-content-token u1 "https://example.com/content-metadata.json")
```

#### `withdraw-stake`
Recover staked tokens after voting period
```clarity
(withdraw-stake u1)
```

### Read-Only Functions

#### `get-proposal`
Retrieve proposal details by ID
```clarity
(get-proposal u1)
```

#### `get-proposal-status`
Check current status of a proposal
```clarity
(get-proposal-status u1)
```

#### `get-all-proposal-data`
Get comprehensive proposal information
```clarity
(get-all-proposal-data u1)
```

#### `get-user-voting-power`
Check a user's total voting power for a proposal
```clarity
(get-user-voting-power 'SP1ABC... u1)
```

## 🎮 Usage Instructions

### For Creators 👨‍🎨

1. **Submit Proposal**: Create your content proposal with title, description, content type, and funding amount
2. **Stake Minimum**: Pay the minimum stake (1,000,000 µSTX) to activate your proposal
3. **Promote**: Share your proposal with the community to gather votes and support
4. **Wait for Voting**: Voting period lasts 1,008 blocks (~1 week)
5. **Execute if Successful**: If your proposal gets enough votes, execute it to receive funding
6. **Create Content**: Produce the promised content
7. **Mint Token**: Mint an NFT token representing your completed work

### For Community Members 🎪

1. **Browse Proposals**: Check active proposals using read-only functions
2. **Vote**: Support proposals you like by voting with STX tokens
3. **Stake More**: Add additional stakes to proposals you strongly support
4. **Track Progress**: Monitor proposal status and voting results
5. **Recover Stakes**: Withdraw your stakes after voting periods end

## 📊 Platform Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| Minimum Stake | 1,000,000 µSTX | Required stake to create proposals |
| Voting Period | 1,008 blocks | Duration of voting (~1 week) |
| Min Votes for Execution | 5 votes | Minimum votes needed to execute |

## 🔐 Security Features

- ✅ **Stake Requirements**: Prevents spam proposals through minimum staking
- ✅ **Time Locks**: Voting periods prevent rushed decisions
- ✅ **Access Controls**: Only creators can mint tokens for their proposals
- ✅ **Emergency Controls**: Contract owner can emergency withdraw if needed
- ✅ **Vote Uniqueness**: One vote per user per proposal

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- STX tokens for testing
- Basic understanding of Clarity smart contracts

### Local Development

1. Clone the repository
```bash
git clone https://github.com/your-username/Fan-Voted-Content-Creation-Platform.git
cd Fan-Voted-Content-Creation-Platform
```

2. Check contract syntax
```bash
clarinet check
```

3. Run tests (if available)
```bash
clarinet test
```

4. Deploy to testnet
```bash
clarinet deploy --testnet
```

## 🎯 Use Cases

### 🎬 Animation Studios
- Propose animated series episodes
- Let fans vote on storylines
- Fund production through community support

### 🎙️ Podcast Creators
- Submit podcast episode ideas
- Community chooses topics
- Receive funding for quality production

### 📺 Video Content
- YouTube/streaming content proposals
- Fan-driven content selection
- Direct creator-fan relationship

## 📈 Benefits

### For Creators
- 💸 **Direct Funding**: No intermediaries or traditional gatekeepers
- 🎯 **Market Validation**: Know what content your audience wants
- 🤝 **Community Building**: Stronger connection with supporters
- 💎 **NFT Revenue**: Additional income from content tokens

### For Fans
- 🗳️ **Content Influence**: Directly impact what gets created
- 🎁 **Early Access**: Support favorite creators early
- 💰 **Potential Returns**: Recover stakes and potentially earn from NFTs
- 🌟 **Community Status**: Recognition as early supporters

## ⚠️ Important Notes

- All stake amounts are in micro-STX (µSTX)
- Voting periods cannot be extended once started
- Stakes can only be withdrawn after voting periods end
- Only proposal creators can mint content tokens
- Emergency withdrawal function exists for contract security

## 🤝 Contributing

We welcome contributions! Please feel free to submit pull requests or open issues for:
- Bug fixes 🐛
- Feature enhancements ✨
- Documentation improvements 📚
- Test coverage 🧪

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)

---

*Built with ❤️ for the creator economy on Stacks blockchain* 🌟
