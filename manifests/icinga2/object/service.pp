# Export a service definition to the icinga system
# @param service_name  Name for this service
# @param display_name  A short description for this service
# @param check_command Icinga check command for this service
# @param on_target     Run the service check locally on the target host that is being checked
# @param worker        Endpoint to run this service's check from, if not from the host itself
# @param host_name     Icinga host that this service belongs to
# @param vars          Variables (and their values) to set for this object
# @param check_interval  cf. icinga2::object::service
# @param retry_interval  cf. icinga2::object::service
define mon::icinga2::object::service (
  String                              $check_command = $title,
  String                              $service_name  = $title,
  Optional[String]                    $display_name  = undef,
  Boolean                             $on_target     = true,
  Optional[Stdlib::Host]              $worker        = if $on_target { $trusted['certname'] } else { undef },
  Stdlib::Host                        $host_name     = $trusted['certname'],
  Optional[Icinga2::CustomAttributes] $vars          = undef,

  Optional[Icinga2::Interval]         $check_interval = undef,
  Optional[Icinga2::Interval]         $retry_interval = undef,
) {
  @@icinga2::object::service { "${host_name}::${title}":
    service_name     => $service_name,
    display_name     => $display_name,
    check_command    => $check_command,
    host_name        => $host_name,
    command_endpoint => $worker,
    vars             => $vars,
    target           => "/etc/icinga2/zones.d/master/${host_name}.conf",
    require          => Icinga2::Object::Host[$host_name],
    check_interval   => $check_interval,
    retry_interval   => $retry_interval,
  }
}
