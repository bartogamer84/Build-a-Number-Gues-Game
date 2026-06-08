#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESSES=0

# Pedir username
echo "Enter your username:"
read USERNAME

# Buscar usuario en la BD
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]; then
  # Usuario nuevo
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" > /dev/null
else
  # Usuario existente
  IFS="|" read -r GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Juego
echo "Guess the secret number between 1 and 1000:"

while true; do
  read GUESS

  # Validar que sea entero
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  GUESSES=$(( GUESSES + 1 ))

  if [[ $GUESS -lt $SECRET_NUMBER ]]; then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]; then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

    # Actualizar BD
    CURRENT=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")
    IFS="|" read -r GAMES_PLAYED BEST_GAME <<< "$CURRENT"
    NEW_GAMES=$(( GAMES_PLAYED + 1 ))

    if [[ -z $BEST_GAME || $GUESSES -lt $BEST_GAME ]]; then
      $PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$GUESSES WHERE username='$USERNAME'" > /dev/null
    else
      $PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE username='$USERNAME'" > /dev/null
    fi

    break
  fi
done