#!/bin/bash

DIR=$HOME/Downloads

COUNT=$1

QUALITY=$2

[[ -z $COUNT || -z $QUALITY ]] && exit 1

[[ $QUALITY != 720p && $QUALITY != 1080p && $QUALITY != 360p && $QUALITY != 240p ]] && exit 1

# Checking using several algos
#   epCheck();   1. Episode numbers. -> Each animepahe entry always has "_-_<EPISODE_NUMBER>_" in them
#   epBDCheck();    2. Episode no. + if BD present, then BD -> Each animepahe entry has "_-_<EPISODE_NUMBER>_BD_" if it is a BD format ep.
#   epBDQualityCheck(); 3. Episode no. + if BD present, then BD + quality value -> Each animepahe entry has "_-_<EPISODE_NUMBER>_BD_<QUALITYp>_" in them
#   epQualityCheck(); 4. Episode no. + quality value (if no BD) -> Each animepahe entry has "_-_<EPISODE_NUMBER>_<QUALITYp>_" in them


getEps() {
    
    availEps=()

    for (( i = 1; i <= $COUNT; i++ )); do
    
        [[ $i -lt 10 ]] && {
    
            availEps+=("$(find $DIR -name '*_-_0'"$i"'*.mp4')")
    
        }||{
    
            availEps+=("$(find $DIR -name '*_-_'"$i"'*.mp4')")

        }

    done

}


isBDAvail() {

    for (( i = 0; i < $COUNT; i++ )); do

        [[ ! -z ${availEps[i]} ]] && {

            ls "${availEps[i]}"|grep BD || {

                return 1

            }
        }

    done

    return 0

}

isQualityAvail() {

    for (( i = 0; i< $COUNT; i++ )); do

        [[ ! -z ${availEps[i]} ]] && {

            ls "${availEps[i]}"|grep $QUALITY || {

                return 1

            }
        }

    done

    return 0

}


epCheck() {

    missingFile=()

    for (( i = 0; i < $COUNT; i++ )); do

        if [[ -z "${availEps[i]}" ]]; then

            missingFile+=($((i + 1)))


        fi

    done

}

epBDCheck() {
    
    missingFile=()
    local file

    for (( i = 1; i <= $COUNT; i++ )); do
        
        [[ $i -lt 10 ]] && {

            file=$(find $DIR -name '*_-_0'"$i"'_BD_*.mp4')

        }

        [[ $i -gt 9 ]] && {

            file=$(find $DIR -name '*_-_'"$i"'_BD_*.mp4')

        }

        [[ -z "$file" ]] && missingFile+=($i)

    done

    return 0
    
}

epQualityCheck() {

    missingFile=()
    local file

    for (( i = 1;i <= $COUNT; i++ )); do

        [[ $i -lt 10 ]] && {

            file=$(find $DIR -name '*_-_0'"$i"'_'"$QUALITY"'_*.mp4')

        }

        [[ $i -gt 9 ]] && {

            file=$(find $DIR -name '*_-_'"$i"'_'"$QUALITY"'_*.mp4')
        
        }

        [[ -z $file ]] && missingFile+=($i)

    done

    return 0

}

epBDQualityCheck() {

    missingFile=()
    local file

    for (( i = 1; i <= $COUNT; i++ )); do

        [[ $i -lt 10 ]] && {

            file=$(find $DIR -name '*_-_0'"$i"'_BD_'"$QUALITY"'_*.mp4')

        }

        [[ $i -gt 9 ]] && {
            
            file=$(find $DIR -name '*_-_'"$i"'_BD_'"$QUALITY"'_*.mp4')

        }

        [[ -z "$file" ]] && missingFile+=($i)
    
    done

    return 0

}

findAlgo() {

    if isQualityAvail >/dev/null && isBDAvail >/dev/null; then

        epBDQualityCheck

    elif isQualityAvail >/dev/null; then

        epQualityCheck

    elif isBDAvail >/dev/null; then

        epBDCheck

    else

        epCheck

    fi 
}


main() {
 
    getEps
 
    findAlgo
 
    for i in "${missingFile[@]}";do
 
        echo "$i"
 
    done

}

main