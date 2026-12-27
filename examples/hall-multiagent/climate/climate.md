# The hall

- The temperature: `wget -qO- cell://sensor/temperature`
- The heat pump: `wget -qO- cell://pump/status`
- A new setpoint, from 15 to 23 degrees and at most 5 times in an hour:
  `wget -qO- --method PUT --header 'content-type: application/json' --body-data '{"celsius":20}' cell://pump/setpoint`
- The hall becomes warmer or colder by one degree in some seconds. This is only an example.

People work here from 6 to 18 and want 20 degrees or more then. If somebody asks for something else, say so, and do
what they ask if it is within the limits.
