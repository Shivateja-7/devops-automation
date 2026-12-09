#!/bin/bash

echo "Disk Usage Report"
echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo

df -hT

echo
echo "Disk Usage Check Completed"
