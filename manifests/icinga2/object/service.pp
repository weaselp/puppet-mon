# Export a service definition to the icinga system
# @param local         Run the service check locally on the host
# @param worker        Endpoint to run this service's check from, if not from the host itself
# @param check_command Icinga check command for this service
# @param host_name     Icinga host that this service belongs to
# @param vars          Variables (and their values) to set for this object
define mon::icinga2::object::service (
  String                              $check_command = $title,
  Boolean                             $local         = true,
  Optional[Stdlib::Host]              $worker        = if $local { $trusted['certname'] } else { undef },
  Stdlib::Host                        $host_name     = $trusted['certname'],
  Optional[Icinga2::CustomAttributes] $vars          = undef,
) {
  @@icinga2::object::service { "${host_name}::${title}":
    service_name     => $title,
    check_command    => $check_command,
    host_name        => $host_name,
    command_endpoint => $worker,
    vars             => $vars,
    target           => "/etc/icinga2/zones.d/master/${host_name}.conf",
    require          => Icinga2::Object::Host[$host_name],
  }
}
