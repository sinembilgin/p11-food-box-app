#!/bin/zsh
set -e
ulimit -n 8192
cd /Users/sinembilgin/Dev/food_box
flutter run -d 00008150-00017D040178401C --host-vmservice-port=0
