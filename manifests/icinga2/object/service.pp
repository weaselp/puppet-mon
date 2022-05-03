# Export a service definition to the icinga system
# @param worker        Endpoint to run this service's check from, if not from the host itself
# @param check_command Icinga check command for this service
# @param host_name     Icinga host that this service belongs to
define mon::icinga2::object::service (
  String       $check_command = $title,
  Stdlib::Host $worker        = $trusted['certname'],
  Stdlib::Host $host_name     = $trusted['certname'],
) {
  @@icinga2::object::service { "${host_name}::${title}":
    service_name     => $title,
    check_command    => $check_command,
    host_name        => $host_name,
    command_endpoint => $worker,
    target           => "/etc/icinga2/zones.d/master/${host_name}.conf",
    require          => Icinga2::Object::Host[$host_name],
  }
}
