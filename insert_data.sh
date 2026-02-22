#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

# read through the CSV and insert each team exactly once
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WGOALS OGOALS
  do
    # skip header
    if [[ "$WINNER" != "winner" ]]
    then
      # insert winner if not already in teams
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
      if [[ -z $WINNER_ID ]]
      then
        $PSQL "INSERT INTO teams(name) VALUES('$WINNER');"
      fi
    fi

    if [[ "$OPPONENT" != "opponent" ]]
    then
      # insert opponent if not already in teams
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
      if [[ -z $OPPONENT_ID ]]
      then
        $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');"
      fi
    fi

    # after ensuring both teams exist, insert the game
    if [[ "$WINNER" != "winner" && "$OPPONENT" != "opponent" ]]
    then
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
      $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WGOALS, $OGOALS);"
    fi
  done
