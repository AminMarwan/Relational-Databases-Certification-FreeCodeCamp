clear

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Check if there is an argument
if [[ -z $1 ]]
then
  # If there is none 
  echo Please provide an element as an argument.
else

  # else display the data of the element number provided
  # Check using atomic number

  INPUT=$1

  if [[ $1 =~ ^[0-9]+$ ]]
  then
    # Search by atomic number
    ATOMIC_NUMBER_SELECTED=$($PSQL "SELECT * FROM elements WHERE atomic_number = $INPUT;")

    if [[ $ATOMIC_NUMBER_SELECTED ]]
    then
      IFS="|" read -r ATOMIC_NUMBER SYMBOL NAME <<< "$ATOMIC_NUMBER_SELECTED"

      # Get properties
      PROPERTIES=$($PSQL "SELECT * FROM properties WHERE atomic_number = $INPUT;")
      IFS="|" read -r SKIP ATOMIC_MASS MELTING BOILING TYPE_ID <<< "$PROPERTIES"

      TYPE=$($PSQL "SELECT type FROM types WHERE type_id = $TYPE_ID;")

      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    else 
      echo I could not find that element in the database.
    fi

  elif [[ ${#1} -lt 3 ]]
  then
    # Search by symbol
    SYMBOL_SELECTED=$($PSQL "SELECT * FROM elements WHERE symbol = '$INPUT'")

    if [[ $SYMBOL_SELECTED ]]
    then
      IFS="|" read -r ATOMIC_NUMBER SYMBOL NAME <<< "$SYMBOL_SELECTED"

      # Get properties
      PROPERTIES=$($PSQL "SELECT * FROM properties WHERE atomic_number = $ATOMIC_NUMBER;")
      IFS="|" read -r SKIP ATOMIC_MASS MELTING BOILING TYPE_ID <<< "$PROPERTIES"

      TYPE=$($PSQL "SELECT type FROM types WHERE type_id = $TYPE_ID;")

      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    else 
      echo I could not find that element in the database.
    fi

  else
    # Search by name
    NAME_SELECTED=$($PSQL "SELECT * FROM elements WHERE name = '$INPUT'")

    if [[ $NAME_SELECTED ]]
    then
      IFS="|" read -r ATOMIC_NUMBER SYMBOL NAME <<< "$NAME_SELECTED"

      # Get properties
      PROPERTIES=$($PSQL "SELECT * FROM properties WHERE atomic_number = $ATOMIC_NUMBER;")
      IFS="|" read -r SKIP ATOMIC_MASS MELTING BOILING TYPE_ID <<< "$PROPERTIES"

      TYPE=$($PSQL "SELECT type FROM types WHERE type_id = $TYPE_ID;")

      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."
    else 
      echo I could not find that element in the database.
    fi
  fi
fi