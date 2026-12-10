#! /bin/bash
clear 

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != year ]] 
  then
    # echo -e "$YEAR $ROUND: $WINNER vs $OPPONENT \t $WINNER_GOALS:$OPPONENT_GOALS"
    # Get Winner ID
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    # If winner not found
    if [[ -z $WINNER_ID ]]
    then 
      # Insert it
      ADD_WINNER=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER')")
      if [[ $ADD_WINNER == "INSERT 0 1" ]]
      then
        echo Inserted into teams, $WINNER
      fi
      # Get new Winner ID
      WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER'")
    fi
    
    # Get Opponent ID
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    # If opponent not found
    if [[ -z $OPPONENT_ID ]]
    then 
      # Insert it
      ADD_OPPONENT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT')")
      if [[ $ADD_OPPONENT == "INSERT 0 1" ]]
      then 
        echo Inserted into teams, $OPPONENT
      fi
      # Get new opponent ID
      OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT'")
    fi

    # ---------------------------- Variables -------------------------------------
    # YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS WINNER_ID OPPONENT_ID

    # Get Game ID
    GAME_ID=$($PSQL "SELECT game_id FROM games WHERE (year = $YEAR AND round = '$ROUND' AND winner_id = $WINNER_ID AND opponent_id = $OPPONENT_ID)")
    # If not found
    if [[ -z $GAME_ID ]]
    then
      # Insert it
      ADD_GAME=$($PSQL "INSERT INTO games(year,round,winner_id,opponent_id,winner_goals,opponent_goals) VALUES($YEAR,'$ROUND',$WINNER_ID,$OPPONENT_ID,$WINNER_GOALS,$OPPONENT_GOALS)")
      if [[ $ADD_GAME == "INSERT 0 1" ]]
      then
        echo -e "Inserted into games: ($YEAR) $ROUND: $WINNER vs $OPPONENT"
      fi

    fi

  fi  # End of file reading
done