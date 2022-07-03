# Configure icinga2 server
class mon::icinga2::master (
) {
  assert_private()
  if ! defined(Class['mon']) {
    fail('You must include the mon base class first.')
  }

  class{'mon::icinga2::master::icinga2': }
  class{'mon::icinga2::master::icingaweb2':
    ido_db_password        => $mon::icinga2_ido_db_password,
    icingaweb_api_password => $mon::icinga2_icingaweb_api_password,
  }

  Icinga2::Object::Host    <<| tag == 'mon::icinga2::object::host'    |>>
  Icinga2::Object::Service <<| tag == 'mon::icinga2::object::service' |>>

  file { [
    '/etc/icinga2/zones.d/master',
    '/etc/icinga2/zones.d/global-templates',
    ]:
    ensure  => directory,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    force   => true,
    recurse => true,
    purge   => true,
  }
}
