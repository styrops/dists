# The hall

- In Python, `cellsh.get("cell://hall/temperature")["celsius"]` is the temperature. It is measured each second.
- `cellsh.put("cell://pump/power", {"percent": 35.5})` sets the power of the heat pump, from 0 to 60 percent.
- `cellsh.get("cell://pump/status")["percent"]` is what the pump gives now. It changes by at most 5 percent in a second.
- If the pump hears nothing for 30 seconds, it goes to 25 percent by itself. So the regulator has to say its value again
  and again, every 2 seconds or so, also when it is the same.
- The hall is slow: after a change of the power it takes minutes until the temperature stays. The heat comes to the sensor
  some seconds late, so a regulator that does too much makes the temperature swing.
- Sometimes somebody opens the big door, and it becomes colder for a while.
