#!/bin/bash
ddcutil getvcp 10 --terse | cut -f 4 -d ' ' 2>/dev/null
