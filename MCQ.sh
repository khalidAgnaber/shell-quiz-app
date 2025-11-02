#!/bin/bash
progress_file="progress.txt"
pre_questions_file="questions.txt"
questions_file="shuffled_questions.txt"
answers_file="answers.txt"
shuffled_ans_file="shuffled_answers.txt"

# Declare global arrays: questions, answers, answered_indices, & shuffled_indices
declare -a questions
declare -a answers
declare -a answered_indices
declare -a shuffled_indices

# Starting Menu
echo "1. Start a New Game"
echo "2. Load a Game"
echo "3. Exit"
echo -n "Select an Option: "
read option

#Shuffle Questions and Store new order in a File
Shuffle_Questions() {
    # Read Questions into an Array 
    IFS=$'\n' read -d '' -r -a questions < "$pre_questions_file"

    # Read Answers into an Array 
    IFS=$'\n' read -d '' -r -a answers < "$answers_file"

    # Generate a random order for unanswered questions 
    unanswered_indices=($(comm -23 <(seq 0 $(( ${#questions[@]} - 1 ))) <(printf "%s\n" "${answered_indices[@]}")))
    shuffled_indices=($(gshuf -e "${unanswered_indices[@]}"))

    # Initialize an array to store the shuffled questions
    declare -a shuffled_questions=()

    # Loop through the shuffled indices and add the corresponding question to the shuffled_questions array
    for index in "${shuffled_indices[@]}"; do
        shuffled_questions+=("${questions[$index]}")
        shuffled_answers+=("${answers[$index]}")
    done

    # Write shuffled questions and answers to a file
    printf "%s\n" "${shuffled_questions[@]}" > "shuffled_questions.txt"
    printf "%s\n" "${shuffled_answers[@]}" > "shuffled_answers.txt"
}
# Remove an Incorrect Answer
remove_incorrect_answers() {
    local correct=$1
    shift  # Remove the first parameter, which is the correct answer
    local opts=("$@") # Put the remaining arguments as options to possibly remove
    local incorrect=()

    # Make sure that the correct answer is not removed and Add the indices of the other option to the incorrect array
    for i in "${!opts[@]}"; do
        if [ "${opts[$i]}" != "$correct" ]; then
            incorrect+=("$i")
        fi
    done
    # Randomly select 2 incorrect answer to remove
    if [ ${#incorrect[@]} -gt 1 ]; then
        local to_remove=${incorrect[$RANDOM % ${#incorrect[@]}]}
        unset 'opts[to_remove]'

        # To avoid removing twice the same option we need to take option (randomly) and compare it with the one taking before 
        local new_remove
        while true; do
            new_remove=${incorrect[$RANDOM % ${#incorrect[@]}]}
            if [ "$new_remove" != "$to_remove" ]; then
                unset 'opts[new_remove]'
                break
            fi
        done
    fi

    # Print out remaining options
    echo "${opts[@]}"
}

progress_bar_show() {
    local answered=("$@") 
    local count=0
    local nbr_ans=0
    
    echo -n "Progress Bar: (Answered Questions So Far) "
    for ans in "${answered[@]}"; do
        echo -n "*"
        ((count++))  
    done
    nbr_ans=$count
    while [[ $count -lt 15 ]]; do
        echo -n "-"
        ((count++)) 
    done

    echo -n " ($nbr_ans/15)"  
    echo ""
}

# Start the Game:
start_game() {
    declare -i score=0
    declare -i tries_remaining=5
    declare -i flag=0
    declare -i flag_prompt=0
    declare -i helper_used=0
    declare -i helper_used_2=0

    while true; do
        # Read Questions into an Array 
        IFS=$'\n' read -d '' -r -a questions < "$questions_file"

        # Read Answers into an Array 
        IFS=$'\n' read -d '' -r -a answers < "$shuffled_ans_file"

        # Check if Progress file exists and Load the Progress
        if [ -e "$progress_file" ]; then
            # Read progress file line by line
            local i=0
            while IFS= read -r line
            do
                if [ "$i" -eq 0 ]; then
                    score="$line"
                elif [ "$i" -eq 1 ]; then
                    tries_remaining="$line"
                elif [ "$i" -eq 2 ]; then
                    helper_used="$line"
                elif [ "$i" -eq 3 ]; then
                    helper_used_2="$line"
                else
                    answered_indices+=("$line")
                fi
                ((i++))
            done < "$progress_file"
        fi

        # Generate a random order for unanswered questions 
        unanswered_indices=($(comm -23 <(seq 0 $(( ${#questions[@]} - 1 ))) <(printf "%s\n" "${answered_indices[@]}")))

        if [ ${#unanswered_indices[@]} -eq 0 ]; then
            echo "All questions answered. Final Score: $score points"
            exit 0
        fi

        # Iterate through the questions that have been shuffled
        for index in "${unanswered_indices[@]}"; do
            question="${questions[$index]}"
            answer="${answers[$index]}"

            echo "Question: $question"

            IFS=";" read -a answer_choices <<< "$answer"
            # Extract correct answer
            correct_answer="${answer_choices[1]}"

            # Print each answer
            IFS="," read -a options <<< "${answer_choices[0]}"
            for option in "${options[@]}"; do
                echo "- $option"
            done

            # Check if helper is available and ask to use
            if [[ $helper_used -eq 0 ]]; then
                echo -n "Do you need help on this question? Remove 2 incorrect answers? (y/n): "
                read need_help
                if [[ "$need_help" == "y" ]]; then
                    # Call the function with correct answer followed by options, and read the output into an array
                    IFS=' ' read -a options <<< $(remove_incorrect_answers "$correct_answer" "${options[@]}")
                    helper_used=1
                    # Display options
                    for opt in "${options[@]}"; do
                        echo "- $opt"
                    done
                fi
            fi

            # Check if the user's answer is correct           
            while true; do
                # Prompt the User to select an answer
                echo -n "Please Enter Your Guess: "
                read user_answer
                for opt in "${options[@]}"; do
                    if [[ "$user_answer" == "$opt" ]]; then
                        flag_prompt=1
                        break
                    fi
                done
                if [[ $flag_prompt -eq 1 ]]; then
                    flag_prompt=0
                    break
                fi
                echo "Invalid answer. Please choose a valid option."
            done
                if [ "$user_answer" == "$correct_answer" ]; then
                    score=$((score + 2**(index)+1))  # Update score based on question number
                    answered_indices+=("$index")  # Add the answered question index
                    echo "Correct! Current Score: $score points"
                else
                    echo "Incorrect. The correct answer is: $correct_answer"
                    answered_indices+=("$index")  # Add the answered question index
                    if [[ $helper_used_2 -eq 0 ]]; then
                        echo -n "Do you want to take advantage of your waiver? (y/n): "
                        read choice
                        if [ "$choice" = "y" ]; then
                            echo "Your number of tries remains constant: $tries_remaining"
                            helper_used_2=1
                        else 
                            tries_remaining=$((tries_remaining - 1))
                            echo "Current remaining number of tries is: $tries_remaining"
                        fi 
                    else 
                        tries_remaining=$((tries_remaining - 1))
                        echo "Current remaining number of tries is: $tries_remaining"
                    fi
                    if [ "$tries_remaining" -eq 0 ]; then
                        echo "Your tries have exhausted, You have lost!"
                        flag=1
                        break
                    fi
                fi

            progress_bar_show "${answered_indices[@]}"
   
            # Ask if the user wants to exit after saving progress
            echo -n "Do you want to exit? (y/n): "
            read exit_after_save
            if [ "$exit_after_save" == "y" ]; then
                echo "Exiting."
                flag=1
                break
            fi

            echo "---------------------"

        done

        echo "${score}" > "$progress_file" # Overwrite file with score
        echo "${tries_remaining}" >> "$progress_file"  # Append tries_remaining to the file
        echo "${helper_used}" >> "$progress_file"  # Append helper_used to the file
        echo "${helper_used_2}" >> "$progress_file"  # Append helper_used_2 to the file
        printf "%s\n" "${answered_indices[@]}" >> "$progress_file"  # This writes each element on a new line
        echo "Progress saved."

        # Save final score
        echo "Final Score: $score points"
        if [ "$flag" -eq 1 ]; then
            break
        fi 

    done
}

case $option in
    1) 
        echo "We are going to start by shuffling the questions"
        echo "" > "$progress_file"  
        Shuffle_Questions
        start_game
        ;;
    2)
        start_game
        ;;
    3)
        echo "Hope You Enjoyed the Game, See You Soon"
        ;;
    *)
        echo "Invalid Option Selected. Please Restart the Game"
        ;;
esac