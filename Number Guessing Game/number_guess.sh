#!/bin/bash
clear
PSQL="psql --username=freecodecamp --dbname=number_guess --tuples-only --no-align -c"

# Generate a random number ( 1 to 1000 )
RANDOM_NUMBER=$(( $RANDOM % 1000 + 1 ))
echo Number is: $RANDOM_NUMBER

# Get username
echo "Enter your username:"
read USERNAME

# Get user id
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")

# Check if username is not available
if [[ -z $USER_ID ]]
then
  # Insert new user
  USER_SAVED=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME');")
  USER_ID=$( $PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';" )
  if [[ $USER_SAVED == "INSERT 0 1" ]]
  then 
    echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
  fi 

else
  # if it is available, get user details
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID;")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID;")
  echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
read GUESS
ATTEMPTS=1

# Game logic
while [[ $RANDOM_NUMBER -ne $GUESS ]]
do 
  # input Validation
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
  then # Check if input is not a number
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $RANDOM_NUMBER ]] 
  then # random number is lower 
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $RANDOM_NUMBER ]]
  then # random number is higher
    echo "It's higher than that, guess again:"
  fi

  read GUESS
  ((ATTEMPTS++))
done

echo "You guessed it in $ATTEMPTS tries. The secret number was $RANDOM_NUMBER. Nice job!"
GAME_SAVED=$($PSQL "INSERT INTO games(user_id,guesses) VALUES($USER_ID,$ATTEMPTS);")