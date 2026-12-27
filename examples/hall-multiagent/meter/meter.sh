#!/bin/bash
# Stands for a real meter, or the prices of an electricity exchange. One price
# in cents for each hour of the day.
prices=(6 5 4 4 5 9 18 26 28 24 19 16 14 13 15 19 27 34 36 30 22 15 10 8)
sum=0
cheapest=0
for hour in "${!prices[@]}"; do
    ((sum += prices[hour]))
    ((prices[hour] < prices[cheapest])) && cheapest=$hour
done
while true; do
    printf -v hour '%(%H)T'
    hour=$((10#$hour))
    mailbox set price "{\"hour\":$hour,\"cents\":${prices[hour]},\"average\":$((sum / 24)),\"cheapest\":$cheapest}"
    sleep 10
done
