# Electricity

- The price: `wget -qO- cell://meter/price`. It has the hour now, the price in cents per kWh, the average of the day,
  and the cheapest hour.
- The setpoint of the heat pump: `wget -qO- cell://pump/status`. You cannot change it.
