#!/bin/bash
# https://github.com/MarcDonald/polybar-mic-volume

# Adaptado para pactl: o pacmd só fala com o daemon do PulseAudio, e aqui quem
# responde é o pipewire-pulse ("No PulseAudio daemon running").
SOURCE="${2:-@DEFAULT_SOURCE@}"
VOLUME_STEP=5

display_volume() {
	if [ -z "$volume" ]; then
	  echo "No Mic Found"
	else
	  volume="${volume//[[:blank:]]/}"
	  if [[ "$mute" == *"yes"* ]]; then
	    echo "%{+u}%{u#ef5350}  $volume %{u-}%{-u}"
	  elif [[ "$mute" == *"no"* ]]; then
	    echo "  $volume "
	  else
	    echo "$volume !"
	  fi
	fi
}

case $1 in
	"show-vol")
		volume=$(pactl get-source-volume "$SOURCE" | awk -F/ '/^Volume:/{print $2; exit}')
		mute=$(pactl get-source-mute "$SOURCE")
		display_volume
		;;
	"inc-vol")
		pactl set-source-volume "$SOURCE" +${VOLUME_STEP}%
		;;
	"dec-vol")
		pactl set-source-volume "$SOURCE" -${VOLUME_STEP}%
		;;
	"mute-vol")
		pactl set-source-mute "$SOURCE" toggle
		;;
	*)
		echo "Invalid script option"
		;;
esac
