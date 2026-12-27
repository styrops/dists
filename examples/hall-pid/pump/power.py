#!/usr/bin/env python3
# cellsh starts this for each new power that the rules let in. What came, such
# as {"percent":35.5}, is the input.
import json
import os
import time

percent = json.loads(input())["percent"]
with open("/wanted.new", "w") as file:
    json.dump({"percent": percent, "time": time.time()}, file)
os.replace("/wanted.new", "/wanted")
print('{"ok":true}')
