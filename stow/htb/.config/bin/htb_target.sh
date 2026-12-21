#!/bin/sh

ip_target=$(cat ~/.config/bin/target | awk '{print $1}')
name_target=$(cat ~/.config/bin/target | awk '{print $2}')

if [ -n "$ip_target" ] && [ -n "$name_target" ]; then
	echo "%{F#8bcc6a}什%{F#FFFFFF} $ip_target - $name_target"
elif [ "$(wc -w < ~/.config/bin/target)" -eq 1 ]; then
	echo "%{F#8bcc6a}什%{F#FFFFFF} $ip_target"
else
	echo "%{F#8bcc6a}ﲅ %{u-}%{F#FFFFFF} No target"
fi

