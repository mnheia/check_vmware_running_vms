Copyright (c) 2019, Mnheia <mnheia@gmail.com>

Contributors: Danilo Godec

# check_vmware_running_vms
A Nagios plugin to check the number of running VMs in a VMware ESXi environment.

# Example
## Server Side

You will need to define the command:

```
define command {
        command_name            check_vmware_running_vms
        command_line            $USER1$/check_vmware_running_vms.sh $ARG1$ $ARG2$ $ARG3$
}
```

You will need to define the service:

```
define service {
        service_description     RUNNING_VMS
        host_name               hostname
        use                     service-name
        check_command           check_vmware_running_vms!monitoring-user!$HOSTADDRESS$!1
}
```

The final argument is the expected number of running VMs.

## Client Side

Configure SSH key authentication from the monitoring server to the ESXi host. Passwords should not be stored in Nagios configuration or passed on the command line.

Test the connection before using the plugin:

```
ssh monitoring-user@esxi-host 'esxcli vm process list'
```

# Requirements
- Bash
- OpenSSH client
- SSH access to the ESXi host
- ESXi user allowed to run `esxcli vm process list`

# Bugs
Please report any bugs or feature requests through the web interface at https://github.com/mnheia/check_vmware_running_vms/issues
