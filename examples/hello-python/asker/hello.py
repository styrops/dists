#!/usr/bin/env python3
import cellsh

greeting = cellsh.get("cell://world/greeting")
print(greeting["text"], "I have said this", greeting["times"], "times.")
