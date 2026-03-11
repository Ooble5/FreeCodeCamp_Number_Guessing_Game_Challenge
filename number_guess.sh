#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate random number
NUMBER_TO_GUESS=$((1 + $RANDOM % 1000))
echo $NUMBER_TO_GUESS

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
echo "Guess the secret number between 1 and 1000:"
read FIRST_GUESS

GUESS_COUNT=1

SECRET_NUMBER_FUNCTION() {
  if [[ ! $1 =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    read NEW_GUESS
    SECRET_NUMBER_FUNCTION $NEW_GUESS
  elif (( $1 < $NUMBER_TO_GUESS ))
  then
    GUESS_COUNT=$(( GUESS_COUNT + 1 ))
    echo "It's higher than that, guess again:"
    read NEW_GUESS
    SECRET_NUMBER_FUNCTION $NEW_GUESS
  elif (( $1 > $NUMBER_TO_GUESS ))
  then 
    GUESS_COUNT=$(( GUESS_COUNT + 1 ))
    echo "It's lower than that, guess again:"
    read NEW_GUESS
    SECRET_NUMBER_FUNCTION $NEW_GUESS
  else
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $NUMBER_TO_GUESS. Nice job!"
  fi
}
SECRET_NUMBER_FUNCTION $FIRST_GUESS

# Update database

if [[ -z $GAMES_PLAYED ]]
then
  INSERT_FIRST_G_P=$($PSQL "UPDATE user_info SET games_played = 1 WHERE username = '$USERNAME'")
  INSERT_FIRST_BEST=$($PSQL "UPDATE user_info SET best_game = $GUESS_COUNT WHERE username = '$USERNAME'")
else
  NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
  INSERT_DATA_G_P=$($PSQL "UPDATE user_info SET games_played = $NEW_GAMES_PLAYED WHERE username = '$USERNAME'")
  if (( $GUESS_COUNT < $BEST_GAME ))
  then
    INSERT_NEW_BEST=$($PSQL "UPDATE user_info SET best_game = $GUESS_COUNT WHERE username = '$USERNAME'")
  fi
fi