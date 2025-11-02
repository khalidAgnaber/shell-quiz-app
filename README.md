# MCQ Quiz Game - Shell Script Project

A command-line multiple-choice question (MCQ) quiz game implemented in Bash. This interactive quiz application features question shuffling, progress tracking, helper options, and a scoring system.

## Features

- **Interactive Quiz Interface**: Answer multiple-choice questions from a question bank
- **Question Shuffling**: Questions are randomly shuffled each new game
- **Progress Tracking**: Save and resume your game progress
- **Score System**: Points calculated based on question index (score = 2^index + 1)
- **Helper Features**:
  - **Remove 2 Incorrect Answers**: One-time option to eliminate 2 wrong answers (per game)
  - **Waiver**: One-time option to avoid losing a try on an incorrect answer (per game)
- **Tries System**: 5 tries available - game ends when tries are exhausted
- **Progress Bar**: Visual indicator showing answered questions (X/15)

## Prerequisites

- **Bash Shell**: Requires Bash shell environment
- **gshuf**: The script uses `gshuf` command for shuffling (macOS version of `shuf`)
  - On Linux, you may need to replace `gshuf` with `shuf` or install `coreutils`
  - On macOS: `gshuf` is typically available via Homebrew's `coreutils`

## Installation

1. Clone or download this project to your local machine
2. Ensure the script has execute permissions:
   ```bash
   chmod +x MCQ.sh
   ```

## Usage

Run the script:
```bash
./MCQ.sh
```

### Menu Options

1. **Start a New Game**: 
   - Clears previous progress
   - Shuffles all questions randomly
   - Begins a fresh quiz session

2. **Load a Game**: 
   - Resumes from previously saved progress
   - Continues with unanswered questions
   - Maintains your current score and remaining tries

3. **Exit**: 
   - Exits the game without starting

## Game Mechanics

### Scoring
- Points are calculated using the formula: `score = 2^index + 1` where `index` is the question number
- Only correct answers contribute to your score
- Final score is displayed when all questions are answered or game ends

### Question Format
- Each question presents 4 multiple-choice options
- Enter the exact text of your chosen answer
- Invalid answers prompt you to choose again

### Helper Options

#### Remove 2 Incorrect Answers
- Available once per game
- Removes 2 randomly selected incorrect answers
- Helps narrow down your choices to 2 options

#### Waiver
- Available once per game
- Can be used when you answer incorrectly
- Prevents losing a try for that incorrect answer

### Tries System
- Start with 5 tries
- Each incorrect answer (without using waiver) reduces tries by 1
- Game ends when tries reach 0
- Progress is saved after each question

### Progress Tracking
- Progress is automatically saved after each question
- Progress includes:
  - Current score
  - Remaining tries
  - Helper usage status
  - List of answered question indices
- Progress file is created/updated in `progress.txt`

## File Structure

```
Shell_Project/
├── MCQ.sh                 # Main game script
├── questions.txt          # Original questions file (15 questions)
├── answers.txt           # Answers file with options and correct answers
├── shuffled_questions.txt # Generated file with shuffled questions
├── shuffled_answers.txt  # Generated file with shuffled answers (matching shuffled questions)
├── progress.txt          # Game progress file (score, tries, helpers, answered indices)
└── README.md            # This file
```

## File Formats

### questions.txt
One question per line:
```
What is the capital of Japan?
What element is denoted by the symbol 'H'?
...
```

### answers.txt
Format: `option1,option2,option3,option4;correct_answer`
```
Beijing,Tokyo,Seoul,Bangkok;Tokyo
Hydrogen,Helium,Oxygen,Nitrogen;Hydrogen
...
```

### progress.txt
Format:
- Line 1: Score
- Line 2: Remaining tries
- Line 3: Helper 1 used (0 or 1)
- Line 4: Helper 2 used (0 or 1)
- Line 5+: Answered question indices (one per line)

## Game Flow

1. **Menu Selection**: Choose to start new game, load game, or exit
2. **Question Shuffling** (New Game Only): Questions are randomly shuffled
3. **Question Display**: Current question and 4 answer options are shown
4. **Helper Option** (if available): Option to remove 2 incorrect answers
5. **Answer Input**: User enters their answer
6. **Feedback**: 
   - Correct: Score increases, question marked as answered
   - Incorrect: Correct answer shown, waiver option (if available), tries may decrease
7. **Progress Update**: Progress bar displayed, progress saved
8. **Continue/Exit**: Option to continue or exit after each question
9. **Game End**: When all questions answered or tries exhausted

