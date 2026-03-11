#!/bin/bash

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



# Secret number script