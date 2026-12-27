#!/usr/bin/env python3
# Stands for a real hall with a sensor, but is about 100 times faster.
import random
import time

import cellsh

OUTSIDE = 5.0  # degrees
WARMTH = 0.45  # degrees for each percent of power, when the hall is warm through
SLOWNESS = 90  # seconds
DELAY = 4  # seconds until the heat comes to the sensor

celsius = 16.0
on_the_way = [25.0] * DELAY
second = 0
while True:
    try:
        on_the_way.append(cellsh.get("cell://pump/status")["percent"])
    except (cellsh.Refused, ConnectionError):
        on_the_way.append(on_the_way[-1])
    # The big door is open for 20 seconds every 5 minutes.
    door = 3.0 if second % 300 >= 280 else 0.0
    celsius += (OUTSIDE - door + WARMTH * on_the_way.pop(0) - celsius) / SLOWNESS
    cellsh.set("temperature", {"celsius": round(celsius + random.gauss(0, 0.03), 2)})
    second += 1
    time.sleep(1)
