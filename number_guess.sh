#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate random number
NUMBER_TO_GUESS=$((1 + $RANDOM % 1000))

# Ask for username
echo Enter your username:
read USERNAME
USERNAME_STRING="$USERNAME"
while (( ${#USERNAME_STRING} > 22 ))
do
  echo Username cannot be longer than 22 characters. Please enter a valid username:
  read USERNAME
  USERNAME_STRING="$USERNAME"
done

# Check if username in database
USER_ID=$($PSQL "SELECT user_id FROM user_info WHERE username = '$USERNAME'")
if [[ -z $USER_ID ]]
then
echo "Welcome, $USERNAME! It looks like this is your first time here."
UPDATE_USERNAME=$($PSQL "INSERT INTO user_info(username) VALUES('$USERNAME')")
else
GAMES_PLAYED=$($PSQL "SELECT games_played FROM user_info WHERE user_id = $USER_ID")
BEST_GAME=$($PSQL "SELECT best_game FROM user_info WHERE user_id = $USER_ID")
echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Secret number script

# Update database