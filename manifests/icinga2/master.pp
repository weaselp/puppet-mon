# Configure icinga2 server
#
# @param ido_db_password         See mon::icinga2
# @param icingaweb_api_password  See mon::icinga2
class mon::icinga2::master (
  String $ido_db_password,
  String $icingaweb_api_password,
) {
  assert_private()
  assert_type(Boolean, $mon::icinga2::is_master)

  class{'mon::icinga2::master::icinga2': }
  class{'mon::icinga2::master::icingaweb2':
    ido_db_password        => $ido_db_password,
    icingaweb_api_password => $icingaweb_api_password,
  }

  Icinga2::Object::Host <<| |>>
  Icinga2::Object::Service <<| |>>

  file { [
    '/etc/icinga2/zones.d/master',
    '/etc/icinga2/zones.d/global-templates',
    ]:
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755'
  }
}
