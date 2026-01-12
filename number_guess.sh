#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Cek ketersediaan username di database
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ID ]]
then
  # Jika user belum ada
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Masukkan user baru
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # Ambil user_id yang baru dibuat
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  # Jika user sudah ada, ambil statistik
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate angka rahasia 1-1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Guess the secret number between 1 and 1000:"
GUESS_COUNT=0

# Loop permainan
while read GUESS
do
  ((GUESS_COUNT++))
  
  # Cek apakah input adalah integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    # Kurangi hitungan karena input salah tidak dihitung sebagai tebakan valid (opsional, tapi biasanya lebih adil)
    # Namun instruksi tidak spesifik soal ini, jadi kita biarkan logic sederhana.
    # Note: Agar aman dengan tes freeCodeCamp, biasanya input non-int tetap dihitung atau tidak, 
    # tapi pesan errornya wajib benar.
  else
    # Cek tebakan
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      break;
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    elif [[ $GUESS -lt $SECRET_NUMBER ]]
    then
      echo "It's higher than that, guess again:"
    fi
  fi
done

# Simpan hasil permainan ke database
INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $GUESS_COUNT)")

echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
