#!/bin/bash

prevYR=$(cat ProgramFiles/y_center_r)
prevYD=$(cat ProgramFiles/y_center_d)

dstartsAt=$(echo "($prevYD + 100)/2"|bc)
dendsAt=$(echo "$dstartsAt + 100"|bc)
dx=700

#rstartsAt=200
#rendsAt=250
rstartsAt=$(echo "($prevYR + 100)/2 + 40"|bc)
rendsAt=$(echo "$rstartsAt + 100"|bc)
rx=435

step=2

mode=$1
diff=$2
[[ -z "$mode" || -z "$diff" ]] && {
    echo -e "Specify a mode\tr|d\nSpecify a diff value\t[int]"
    exit 1
}

[[ "$mode" != 'r' && "$mode" != 'd' ]] && {
    echo -e "Invalid mode\tenter r|d"
    exit 1
}

if [[ "$mode" == 'r' ]]; then
    startAt=$((rstartsAt+10*diff))
    endAt=$((rendsAt+10*diff))
    x=$rx

elif [[ "$mode" == 'd' ]]; then
    startAt=$((dstartsAt+10*diff))
    endAt=$((dendsAt+10*diff))
    x=$dx
fi
sleep 2
mapfile -t colorArray < <(
    for ((i=startAt;i<endAt;i+=$step));do 
        ydotool mousemove -a -x $x -y $i.195
        hyprpicker -z --format=rgb --output-format='{0}{1}{2}' & sleep 0.1
        ydotool click 0xC0>/dev/null;wait;done)

for j in ${colorArray[@]}; do echo $j;done
echo -e "$step\n$startAt"