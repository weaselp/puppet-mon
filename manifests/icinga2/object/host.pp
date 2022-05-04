# Export a host definition to the icinga system
# @param host_name Name of this icinga host
# @param address   IPv4 address of the host
# @param address6  IPv6 address of the host
# @param vars      Variables (and their values) to set for this object
define mon::icinga2::object::host (
  Stdlib::Host $host_name = $title,
  Optional[Stdlib::IP::Address::V4::Nosubnet] $address  = $facts['networking']['ip'],
  Optional[Stdlib::IP::Address::V6::Nosubnet] $address6 = $facts['networking']['ip6'],
  Optional[Icinga2::CustomAttributes] $vars = undef,
) {
  @@icinga2::object::host { $host_name:
    address       => $address,
    address6      => $address6,
    check_command => 'hostalive',
    vars          => $vars,
    target        => "/etc/icinga2/zones.d/master/${host_name}.conf",
    order         => 10,
  }
}
