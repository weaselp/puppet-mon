# Monitor basic services on our hosts.
#
# @param addresses List of addresses for this host.
#   Override addresses list.
class mon::services (
  Optional[Array[Stdlib::IP::Address::Nosubnet]] $addresses = undef,
) {
  mon::icinga2::object::host { $trusted['certname']:
    addresses => $addresses,
  }

  include mon::service::disk_all
  include mon::service::ping

  mon::service { 'icinga': }
  mon::service { 'load': }
  mon::service { 'procs': }
  mon::service { 'procs/procs-zombies':
    vars_default => {
      state    => 'Z',
      warning  => 10,
      critical => 20,
    }
  }
  mon::service { 'ssh': }
  mon::service { 'swap': }
  mon::service { 'users': }
}
