# 🧠 On-Chain Quiz with Rewards

A decentralized quiz platform built on Stacks blockchain where users can answer questions and earn tokens for correct answers! 🎯

## 🌟 Features

 📝 Create multiple-choice quizzes with 4 options
- 🏆 Earn tokens for correct answers
- 📊 Track user scores and accuracy
- 🎮 Prevent duplicate answers per quiz
- 👑 Admin controls for quiz management
- 💰 Token transfer functionality
- 📈 Leaderboard and statistics-

## 🚀 Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for testing

### Installation

```bash
git clone <your-repo>
cd on-chain-quiz-with-rewards
clarinet console
```

## 🎯 Usage

### For Quiz Creators (Contract Owner)

#### Create a Quiz
```clarity
(contract-call? .on-chain-quiz-with-rewards create-quiz 
  "What is 2+2?" 
  "3" 
  "4" 
  "5" 
  "6" 
  u2 
  u100)
```

#### Batch Create Quizzes
```clarity
(contract-call? .on-chain-quiz-with-rewards batch-create-quizzes 
  (list 
    {question: "What is the capital of France?", option-a: "London", option-b: "Paris", option-c: "Berlin", option-d: "Madrid", correct-answer: u2, reward-amount: u50}
  ))
```

#### Deactivate Quiz
```clarity
(contract-call? .on-chain-quiz-with-rewards deactivate-quiz u1)
```

### For Players

#### Answer a Quiz
```clarity
(contract-call? .on-chain-quiz-with-rewards answer-quiz u1 u2)
```

#### Check Your Score
```clarity
(contract-call? .on-chain-quiz-with-rewards get-user-score tx-sender)
```

#### Check Token Balance
```clarity
(contract-call? .on-chain-quiz-with-rewards get-token-balance tx-sender)
```

#### Transfer Tokens
```clarity
(contract-call? .on-chain-quiz-with-rewards transfer-tokens u50 'ST1RECIPIENT...)
```

### Read-Only Functions

#### Get Quiz Details
```clarity
(contract-call? .on-chain-quiz-with-rewards get-quiz u1)
```

#### Calculate User Accuracy
```clarity
(contract-call? .on-chain-quiz-with-rewards calculate-accuracy tx-sender)
```

#### Get Quiz Statistics
```clarity
(contract-call? .on-chain-quiz-with-rewards get-quiz-stats u1)
```

## 📋 Contract Functions

### Public Functions
- `create-quiz` - Create a new quiz (owner only)
- `answer-quiz` - Submit an answer to a quiz
- `deactivate-quiz` - Disable a quiz (owner only)
- `fund-reward-pool` - Add funds to reward pool (owner only)
- `transfer-tokens` - Transfer quiz tokens between users
- `batch-create-quizzes` - Create multiple quizzes at once (owner only)

### Read-Only Functions
- `get-quiz` - Get quiz details
- `get-user-answer` - Get user's answer for a specific quiz
- `get-user-score` - Get user's overall statistics
- `get-token-balance` - Get user's token balance
- `calculate-accuracy` - Calculate user's accuracy percentage
- `get-quiz-stats` - Get quiz statistics
- `get-leaderboard-data` - Get multiple users' scores
- `get-user-quiz-history` - Get user's quiz answer history

## 🎮 Game Mechanics

1. **Quiz Creation**: Only contract owner can create quizzes
2. **Answer Submission**: Users can answer each quiz only once
3. **Scoring**: Correct answers earn tokens immediately
4. **Statistics**: Track total correct, total answered, and total earned
5. **Token Economy**: Earned tokens can be transferred between users

## 🏗️ Contract Structure

- **Quizzes**: Stored with question, 4 options, correct answer, and reward amount
- **User Answers**: Track each user's answer per quiz with correctness
- **User Scores**: Aggregate statistics per user
- **Quiz Tokens**: Fungible tokens earned through correct answers

## 🔒 Security Features

- Owner-only functions for quiz management
- Prevention of duplicate answers
- Input validation for answer choices
- Quiz activation/deactivation controls

## 🎯 Error Codes

- `u100` - Owner only operation
- `u101` - Quiz not found
- `u102` - Already answered this quiz
- `u103` - Invalid answer choice
- `u104` - Quiz not active
- `u105` - Insufficient funds

## 🚀 Future Enhancements

- Time-limited quizzes
- Category-based quizzes
- Multiplayer competitions
- NFT rewards for achievements
- Community-created quizzes

Happy quizzing! 🎉
```

**Git Commit Message:**
```
feat: implement on-chain quiz platform with token rewards and scoring system
```

**GitHub Pull Request Title:**
```
🧠 Add On-Chain Quiz Platform with Token Rewards
```

**GitHub Pull Request Description:**
```
## 🎯 Overview
Implements a complete on-chain quiz platform where users can answer multiple-choice questions and earn tokens for correct answers.

## ✨ Features Added
- Quiz creation and management system
- Token-based reward mechanism  
- User scoring and statistics tracking
- Answer validation and duplicate prevention
- Batch quiz creation functionality
- Token transfer capabilities
- Leaderboard and analytics functions

## 🔧 Technical Implementation
- Fungible token contract for rewards
- Data maps for quizzes, answers, and user scores
- Owner-only administrative functions
- Comprehensive error handling
- Read-only functions for data retrieval

## 🎮 Core Functionality
- Create quizzes with 4 multiple-choice options
- Users earn tokens for correct answers
- Track accuracy and performance metrics
- Prevent duplicate quiz attempts
- Transfer earned tokens between users

Ready for testing and deployment! 🚀

