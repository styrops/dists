#!/usr/bin/env python3
# Says its greeting again and again, since only a new value counts.
import time

import cellsh

times = 0
while True:
    times += 1
    cellsh.set("greeting", {"text": "Hello from another cell!", "times": times})
    time.sleep(1)
