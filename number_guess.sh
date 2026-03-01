#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
RANDOM_NUMBER=$((1 + $RANDOM % 1000))
NUMBER_GUESSES=0
USER_ID=0
MAIN() {

echo "Enter your username:"

read USERNAME_INPUT

USERNAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME_INPUT'")

if [[ -z $USERNAME ]]
then
  echo "Welcome, $USERNAME_INPUT! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME_INPUT')")
  NEW_USER_ID=$($PSQL "SELECT user_id from users WHERE username='$USERNAME_INPUT'")
  ((USER_ID=$NEW_USER_ID))

else
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games INNER JOIN users USING(user_id) WHERE username='$USERNAME'")
  BEST_GUESSES=$($PSQL "SELECT MIN(guesses) FROM games INNER JOIN users using(user_id) WHERE username='$USERNAME'")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GUESSES guesses."
  
fi
GET_INPUT
}

GET_INPUT() {
  if [[ $1 ]]
  then
    echo $1
    read USER_GUESS
  else
    
    echo Guess the secret number between 1 and 1000:
    read USER_GUESS
  fi
 
  if [[ $USER_GUESS =~ ^[0-9]+$ ]]
  then
    ((NUMBER_GUESSES++))
    if [[ $USER_GUESS -eq $RANDOM_NUMBER ]] 
    then
      echo "You guessed it in $NUMBER_GUESSES tries. The secret number was $RANDOM_NUMBER. Nice job!"
      USER_RESULT=$($PSQL "SELECT username from users WHERE user_id=$USER_ID")
      if [[ -z $USER_RESULT ]]
      then
        return
      else
        GAME_INSERT_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $NUMBER_GUESSES)")
        return
      fi
    elif [[ $USER_GUESS -gt $RANDOM_NUMBER ]]
    then
      GET_INPUT "It's lower than that, guess again:"
    else 
      GET_INPUT "It's higher than that, guess again:"
    fi
  else 
    GET_INPUT "That is not an integer, guess again:"
  fi
}

MAIN