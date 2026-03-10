#!/bin/bash

# Function to display services
display_services() {
  echo "~~~~~ MY SALON ~~~~~"
  echo ""
  echo "Welcome to My Salon, how can I help you?"
  echo ""
  SERVICES=$(psql -U freecodecamp -d salon -t -A -F '|' -c "SELECT service_id, name FROM services ORDER BY service_id;")
  echo "$SERVICES" | while IFS='|' read -r id name; do
    echo "$id) $name"
  done
}

# Main loop
while true; do
  display_services
  echo ""
  read SERVICE_ID_SELECTED

  # Check if service exists
  SERVICE_EXISTS=$(psql -U freecodecamp -d salon -t -A -c "SELECT COUNT(*) FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  if [[ $SERVICE_EXISTS -eq 0 ]]; then
    echo ""
    echo "I could not find that service. What would you like today?"
    continue
  fi

  break
done

echo ""
echo "What's your phone number?"
read CUSTOMER_PHONE

# Check if customer exists
CUSTOMER_INFO=$(psql -U freecodecamp -d salon -t -A -c "SELECT customer_id, name FROM customers WHERE phone = '$CUSTOMER_PHONE';")

if [[ -z $CUSTOMER_INFO ]]; then
  echo ""
  echo "I don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME
  # Insert new customer
  psql -U freecodecamp -d salon -q -c "INSERT INTO customers (name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE');"
  CUSTOMER_ID=$(psql -U freecodecamp -d salon -t -A -c "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")
else
  CUSTOMER_ID=$(echo $CUSTOMER_INFO | cut -d'|' -f1)
  CUSTOMER_NAME=$(echo $CUSTOMER_INFO | cut -d'|' -f2)
fi

SERVICE_NAME=$(psql -U freecodecamp -d salon -t -A -c "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")

echo ""
echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Insert appointment
psql -U freecodecamp -d salon -q -c "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');"

echo ""
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."