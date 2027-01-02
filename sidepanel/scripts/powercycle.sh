#!/usr/bin/env bash
# balanced -> performance -> power-saver -> again

case "$(powerprofilesctl get)" in
    balanced)    next=performance ;;
    performance) next=power-saver ;;
    *)           next=balanced ;;
esac

# not every laptop has performance
powerprofilesctl set "$next" || powerprofilesctl set power-saver
