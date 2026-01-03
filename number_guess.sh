#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=numberguessing -t --no-align -c"

echo Enter your username:
read USERNAME

USER_IN_DB_RESULT=$($PSQL "SELECT username, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_IN_DB_RESULT ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here." 
else
  IFS="|" read USERNAME GAMES_PLAYED BEST_GAME <<< "$USER_IN_DB_RESULT"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

RANDOM_NUMBER=$((RANDOM % 1000 + 1))
TRIES=0

guessGame () {
  GUESS=$1
  ((TRIES++))
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo That is not an integer, guess again:
    read GUESS
    guessGame $GUESS
  else
    if [[ $GUESS -gt $RANDOM_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
      read GUESS
      guessGame $GUESS
    elif [[ $GUESS -lt $RANDOM_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
      read GUESS
      guessGame $GUESS
    else
      echo "You guessed it in $TRIES tries. The secret number was $RANDOM_NUMBER. Nice job!"
    fi
  fi
}

echo Guess the secret number between 1 and 1000:
read GUESS
guessGame $GUESS

if [[ -z $USER_IN_DB_RESULT ]]
then
  ((GAMES_PLAYED++))
  BEST_GAME=$TRIES
  INSERT_USER=$($PSQL "INSERT INTO users (username, games_played, best_game) VALUES ('$USERNAME', $GAMES_PLAYED, $BEST_GAME)")
else
  ((GAMES_PLAYED++))
  if [[ $TRIES < $BEST_GAME ]]
  then
    BEST_GAME=$TRIES
  fi
  INSERT_USER_TRY=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED, best_game = $BEST_GAME WHERE username='$USERNAME'")
fi