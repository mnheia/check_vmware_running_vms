#!/bin/bash

# check_vmware_running_vms is a Nagios plugin to check number of running VMs on VMware ESXi
#
# Copyright (c) 2019, Mnheia <mnheia@gmail.com>
#
# This module is free software; you can redistribute it and/or modify it
# under the terms of GNU general public license (gpl) version 3.
# See the LICENSE file for details.

STATE_OK=0
STATE_WARNING=1
STATE_CRITICAL=2
STATE_UNKNOWN=3

monitoring_user="${1:-}"
host="${2:-}"
desired_vms="${3:-}"

if [ -z "$monitoring_user" ] || [ -z "$host" ] || ! [[ "$desired_vms" =~ ^[0-9]+$ ]]; then
        echo "UNKNOWN: Usage: $(basename "$0") <user> <host> <desired_running_vms>"
        exit $STATE_UNKNOWN
fi

if ! command -v ssh >/dev/null 2>&1; then
        echo "UNKNOWN: ssh is not installed."
        exit $STATE_UNKNOWN
fi

if ! vm_output=$(ssh -o BatchMode=yes -o ConnectTimeout=10 "$monitoring_user@$host" 'esxcli vm process list' 2>&1); then
        echo "UNKNOWN: Unable to query ESXi host: $vm_output"
        exit $STATE_UNKNOWN
fi

display_vms=$(printf '%s\n' "$vm_output" | sed -n 's/^[[:space:]]*Display Name:[[:space:]]*//p')
count_vms=$(printf '%s\n' "$display_vms" | sed '/^[[:space:]]*$/d' | wc -l)
display_vms=$(printf '%s\n' "$display_vms" | paste -sd ' ' -)

if (( count_vms < desired_vms || count_vms == 0 )); then
        echo "CRITICAL: Number of running VMs is $count_vms - less than desired. Running VMs: $display_vms |vms=$count_vms"
        exit $STATE_CRITICAL
elif (( count_vms > desired_vms )); then
        echo "WARNING: Number of running VMs is $count_vms - more than desired. Running VMs: $display_vms |vms=$count_vms"
        exit $STATE_WARNING
else
        echo "OK: Number of running VMs is $count_vms - exactly as desired. Running VMs: $display_vms |vms=$count_vms"
        exit $STATE_OK
fi
