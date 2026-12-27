#!/usr/bin/env python3
# Stands for a real heat pump. What keeps the hall safe is here, and not in the
# regulator: a safe power if the regulator is silent, and no sudden changes.
import json
import time

import cellsh

SAFE = 25  # percent
SILENT = 30  # seconds
FASTEST = 5  # percent in a second


def wanted():
    try:
        with open("/wanted") as file:
            last = json.load(file)
    except FileNotFoundError:
        return SAFE
    return last["percent"] if time.time() - last["time"] < SILENT else SAFE


percent = SAFE
while True:
    percent += max(-FASTEST, min(FASTEST, wanted() - percent))
    cellsh.set("status", {"percent": round(percent, 2)})
    time.sleep(1)
