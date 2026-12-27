# Electricity

- The price: `wget -qO- cell://meter/price`. It has the hour now, the price in cents per kWh, the average of the day,
  and the cheapest hour.
- The setpoint of the heat pump: `wget -qO- cell://pump/status`. You cannot change it.

One degree less saves about 5 percent of what heating costs. Answer with numbers, and say if it is a good time to heat.
