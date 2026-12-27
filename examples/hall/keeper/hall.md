# The hall

- The temperature: `wget -qO- cell://sensor/temperature`
- The heat pump: `wget -qO- cell://pump/status`
- A new setpoint, from 15 to 23 degrees and at most 5 times in an hour:
  `wget -qO- --method PUT --header 'content-type: application/json' --body-data '{"celsius":20}' cell://pump/setpoint`
- The hall becomes warmer or colder by one degree in some seconds. This is only an example.
